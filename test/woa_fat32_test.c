#define _FILE_OFFSET_BITS 64
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>
#include "woa_fat32.h"

static FILE *f;

static int wr(void *c, u32 lba, u32 cnt, const void *b)
{
	if (fseeko(f, (off_t)lba * 512, SEEK_SET))
		return 1;
	return fwrite(b, 512, cnt, f) != cnt;
}

int main(int argc, char **argv)
{
	if (argc != 4)
	{
		fprintf(stderr, "usage: %s <start_lba> <sectors> <image>\n", argv[0]);
		return 2;
	}

	u32 start = strtoul(argv[1], NULL, 0), sct = strtoul(argv[2], NULL, 0);
	f = fopen(argv[3], "r+b");
	if (!f)
	{
		perror(argv[3]);
		return 2;
	}

	static u8 z[128 * 512];
	int r = woa_fat32_format(wr, NULL, start, sct, 0x1234ABCD, z, 128);
	printf("rc=%d\n", r);
	fclose(f);

	return r;
}
