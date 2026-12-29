/*
 * retro-gamma: load a linear colour table (gamma LUT) into Intel graphics.
 *
 * Seen on the GMA 3100 (G33): the hardware uses its table although i915 has
 * the pipe gamma bit off, and i915 programs no table unless it is given one.
 * What is left in it is the VGA text palette: 16 colours, all other shades
 * white. The console looks fine, anti-aliased text falls apart.
 *
 *   retro-gamma      load the table on every active output
 *   retro-gamma -d   also print the display registers and the hardware table
 *                    before and after (G33 / Pineview only)
 */
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <unistd.h>
#include <drm/drm.h>
#include <drm/drm_mode.h>

#define MAX_CRTCS 16
#define MAX_LUT 4096
#define MMIO_SIZE 0x80000

static unsigned int sysfs_hex(const char *card, const char *name)
{
	char path[300];
	unsigned int value = 0;
	snprintf(path, sizeof(path), "/sys/class/drm/%s/device/%s", card, name);
	FILE *f = fopen(path, "r");
	if (f) {
		if (fscanf(f, "%x", &value) != 1)
			value = 0;
		fclose(f);
	}
	return value;
}

/* Read-only look at the display registers; only for chips with this layout */
static void dump(const char *card, const char *when)
{
	static const unsigned int known[] = { 0x29b2, 0x29c2, 0x29d2, 0xa001, 0xa011 };
	unsigned int id = sysfs_hex(card, "device"), i;
	for (i = 0; i < sizeof(known) / sizeof(known[0]) && known[i] != id; i++)
		;
	if (i == sizeof(known) / sizeof(known[0])) {
		printf("%s: no register dump for device %04x\n", when, id);
		return;
	}

	char path[300];
	snprintf(path, sizeof(path), "/sys/class/drm/%s/device/resource0", card);
	int fd = open(path, O_RDONLY | O_SYNC);
	if (fd < 0) {
		printf("%s: %s: %s\n", when, path, strerror(errno));
		return;
	}
	void *map = mmap(NULL, MMIO_SIZE, PROT_READ, MAP_SHARED, fd, 0);
	close(fd);
	if (map == MAP_FAILED) {
		printf("%s: mmap %s: %s\n", when, path, strerror(errno));
		return;
	}

	volatile uint32_t *reg = map;
	for (int pipe = 0; pipe < 2; pipe++) {
		uint32_t conf = reg[(0x70008 + pipe * 0x1000) / 4];
		printf("%s: pipe %c PIPECONF %08x DSPCNTR %08x\n", when, 'A' + pipe,
		       conf, reg[(0x70180 + pipe * 0x1000) / 4]);
		/* The table is only accessible while the pipe is running */
		if (!(conf & 0x80000000u))
			continue;
		for (i = 0; i < 256; i++)
			printf("%06x%c", reg[(0xa000 + pipe * 0x800) / 4 + i] & 0xffffff,
			       i % 8 == 7 ? '\n' : ' ');
	}
	munmap(map, MMIO_SIZE);
}

static int load_linear(const char *card)
{
	static uint16_t lut[MAX_LUT];
	uint32_t crtcs[MAX_CRTCS];
	char path[300];
	int done = 0;

	/* The first opener is DRM master, which setting the table requires */
	snprintf(path, sizeof(path), "/dev/dri/%s", card);
	int fd = open(path, O_RDWR | O_CLOEXEC);
	if (fd < 0) {
		fprintf(stderr, "%s: %s\n", path, strerror(errno));
		return 0;
	}

	struct drm_mode_card_res res = {
		.crtc_id_ptr = (uintptr_t)crtcs,
		.count_crtcs = MAX_CRTCS,
	};
	if (ioctl(fd, DRM_IOCTL_MODE_GETRESOURCES, &res) < 0) {
		fprintf(stderr, "%s: resources: %s\n", path, strerror(errno));
		close(fd);
		return 0;
	}

	for (unsigned int i = 0; i < res.count_crtcs && i < MAX_CRTCS; i++) {
		struct drm_mode_crtc crtc = { .crtc_id = crtcs[i] };
		if (ioctl(fd, DRM_IOCTL_MODE_GETCRTC, &crtc) < 0 || !crtc.mode_valid ||
		    crtc.gamma_size < 2 || crtc.gamma_size > MAX_LUT)
			continue;
		for (uint32_t n = 0; n < crtc.gamma_size; n++)
			lut[n] = n * 0xffffu / (crtc.gamma_size - 1);
		struct drm_mode_crtc_lut set = {
			.crtc_id = crtcs[i],
			.gamma_size = crtc.gamma_size,
			.red = (uintptr_t)lut,
			.green = (uintptr_t)lut,
			.blue = (uintptr_t)lut,
		};
		if (ioctl(fd, DRM_IOCTL_MODE_SETGAMMA, &set) < 0) {
			fprintf(stderr, "%s: crtc %u: %s\n", path, crtcs[i], strerror(errno));
		} else {
			printf("%s: crtc %u: linear table, %u entries\n", path, crtcs[i],
			       crtc.gamma_size);
			done++;
		}
	}
	close(fd);
	return done;
}

int main(int argc, char **argv)
{
	int verbose = argc > 1 && !strcmp(argv[1], "-d");
	int done = 0;
	DIR *dir = opendir("/dev/dri");
	struct dirent *e;

	while (dir && (e = readdir(dir))) {
		if (strncmp(e->d_name, "card", 4) || sysfs_hex(e->d_name, "vendor") != 0x8086)
			continue;
		if (verbose)
			dump(e->d_name, "before");
		done += load_linear(e->d_name);
		if (verbose)
			dump(e->d_name, "after");
	}
	if (dir)
		closedir(dir);
	return done ? 0 : 1;
}
