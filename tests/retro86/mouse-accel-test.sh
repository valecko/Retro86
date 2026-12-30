#!/bin/sh
# Přeloží výpočet zrychlení myši přímo z patche SDL2 a vypíše, kolikrát dál se
# kurzor posune při pomalém, středním a rychlém pohybu. Spouští se z kořene
# projektu, potřebuje gcc.
set -e
P=external/patches-mac-sun/sdl2/0002-evdev-mouse-acceleration.patch
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
{
cat <<'C'
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#define SDL_getenv getenv
#define SDL_atof atof
#define SDL_sqrt sqrt
typedef struct { int mouse_x, mouse_y; double accel_time, accel_x, accel_y; } SDL_evdevlist_item;
C
sed -n '/^+\/\* Mouse acceleration:/,/^ static int SDL_EVDEV_SetRelativeMouseMode/{/^+/s/^+//p}' "$P"
cat <<'C'
static double t(int dx, int dy, double ms, int n)
{
    SDL_evdevlist_item it = {0};
    double now = 1.7e12, x = 0, y = 0;
    int i;
    for (i = 0; i < n; i++) {
        now += ms; it.mouse_x = dx; it.mouse_y = dy;
        SDL_EVDEV_AccelerateMouse(&it, now);
        x += it.mouse_x; y += it.mouse_y;
    }
    return (fabs(x) + fabs(y)) / ((abs(dx) + abs(dy)) * n);
}
int main(void)
{
    double slow = t(1, 0, 8, 100), mid = t(-5, 0, 8, 100), fast = t(20, 10, 8, 100), khz = t(3, 0, 1, 800);
    double s = atof(getenv("SDL_EVDEV_MOUSE_SPEED"));
    printf("speed %.1f: slow x%.2f medium x%.2f fast x%.2f fast at 1000 Hz x%.2f\n", s, slow, mid, fast, khz);
    return !(fabs(slow - 1) < .01 && mid >= 1 && mid <= s && fabs(fast - s) < .02 && fabs(khz - s) < .02);
}
C
} >"$T/a.c"
gcc -Wall -O2 -o "$T/a" "$T/a.c" -lm
for s in 1 2.5 3 10; do SDL_EVDEV_MOUSE_SPEED=$s "$T/a"; done
echo OK
