#pragma once
#include "common.h"

// syscalls
__attribute__((noreturn)) void exit(void);
void putchar(char ch);
int getchar(void);
int readfile(const char *filename, char *buf, int len);
int writefile(const char *filename, char *buf, int len);
