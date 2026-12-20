#!/bin/bash

set -euo pipefail

cd /var/tmp

rm --force --recursive \
	musl \
	linux \
	"${CROSS_COMPILE_TRIPLET}" \
	"${CROSS_COMPILE_TRIPLET}.tar.xz"

if ! git clone https://git.musl-libc.org/git/musl --depth 1; then
	rm --force --recursive musl

	git clone https://github.com/ifduyue/musl.git --depth 1 musl
fi

cd musl

./configure --host=${CROSS_COMPILE_TRIPLET} --prefix=/var/tmp/${CROSS_COMPILE_TRIPLET}
make
make install

cd ..

case "${CROSS_COMPILE_TRIPLET}" in
	'arm'*)
		kernel_arch='arm'
		;;
	'aarch64-'*)
		kernel_arch='arm64'
		;;
	'i386-'* | 'x86_64-'*)
		kernel_arch='x86'
		;;
esac

if ! git clone https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git --depth 1; then
	rm --force --recursive linux

	git clone https://github.com/torvalds/linux.git --depth 1 linux
fi

cd linux

make headers_install ARCH=${kernel_arch} INSTALL_HDR_PATH=/var/tmp/${CROSS_COMPILE_TRIPLET}

cd ..

test -f "/var/tmp/${CROSS_COMPILE_TRIPLET}/include/stdio.h"

tar \
	--directory='/var/tmp' \
	--create \
	--file=- \
	"${CROSS_COMPILE_TRIPLET}" |
		xz \
			--threads='0' \
			--compress \
			-9 > "/var/tmp/${CROSS_COMPILE_TRIPLET}.tar.xz"
