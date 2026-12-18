#!/bin/sh
# woa_fat32.h のホスト検証(要 gcc, dosfstools)
set -e
cd "$(dirname "$0")"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# hekate の utils/types.h の代わりに最小限の型だけを用意する。
mkdir -p "$TMP/stub/utils"
echo 'typedef unsigned char u8; typedef unsigned short u16; typedef unsigned int u32; typedef unsigned long long u64;' > "$TMP/stub/utils/types.h"
gcc -Wall -I"$TMP/stub" -I../nyx/nyx_gui/frontend -o "$TMP/woa_fat32_test" woa_fat32_test.c

# run_case <開始LBA> <セクタ数>
run_case()
{
	start=$1
	sectors=$2
	img="$TMP/esp.img"

	echo "== start=$start sectors=$sectors =="
	# fsck.fat には単体のFATイメージを渡すため、パーティション部分だけを取り出して検証する。
	# テスト対象は開始LBAを引数で受け取るので、イメージ内のオフセットは start * 512 になる。
	dd if=/dev/zero of="$img" bs=512 count=$((start + sectors)) status=none
	"$TMP/woa_fat32_test" "$start" "$sectors" "$img"
	dd if="$img" of="$TMP/part.img" bs=512 skip="$start" count="$sectors" status=none
	fsck.fat -n "$TMP/part.img"
}

run_case 0 524288      # 256MB (nyx が作る ESP サイズ)。
run_case 32768 524288  # 開始LBAが0以外 (Hidden sectors / 書き込み位置の確認)。
run_case 0 204800      # 100MB (最小サイズ)。

echo "OK"
