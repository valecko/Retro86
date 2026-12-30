/*
 * VBoxRT.so je slinkovaná se starou libcrypt.so.1 z glibc; Buildroot má jen
 * libcrypt.so.2 (libxcrypt bez zastaralého API). Volání crypt() jí předat.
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
