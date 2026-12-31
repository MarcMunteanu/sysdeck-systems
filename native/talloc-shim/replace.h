#pragma once
#include <errno.h>
#include <limits.h>
#include <stdarg.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/types.h>
#define TALLOC_BUILD_VERSION_MAJOR 2
#define TALLOC_BUILD_VERSION_MINOR 4
#define TALLOC_BUILD_VERSION_RELEASE 2
#define HAVE_CONSTRUCTOR_ATTRIBUTE 1
#define HAVE_INTPTR_T 1
#define HAVE_VA_COPY 1
#define _PUBLIC_ __attribute__((visibility("default")))
#ifndef MIN
#define MIN(a,b) ((a)<(b)?(a):(b))
#endif
#define discard_const(p) ((void *)((uintptr_t)(p)))
#define discard_const_p(t,p) ((t *)discard_const(p))
