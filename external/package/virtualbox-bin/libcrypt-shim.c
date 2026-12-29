/*
 * VBoxRT.so is linked against glibc's old libcrypt.so.1; Buildroot has only
 * libcrypt.so.2 (libxcrypt without the obsolete API). Pass crypt() on to it.
 */
#include <dlfcn.h>
#include <stddef.h>

typedef char *(*crypt_fn)(const char *, const char *);

char *crypt(const char *key, const char *salt)
{
	static crypt_fn fn;
	if (!fn) {
		void *lib = dlopen("libcrypt.so.2", RTLD_NOW | RTLD_LOCAL);
		if (lib)
			fn = (crypt_fn)dlsym(lib, "crypt");
	}
	return fn ? fn(key, salt) : NULL;
}
