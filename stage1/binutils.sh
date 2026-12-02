#!/usr/bin/env bash

export PREFIX="/opt/clownmdsdk"
export TARGET=m68k-elf
export PATH="$PREFIX/bin:$PATH"

do_as_root() {
	case "$OSTYPE" in
		msys*|cygwin*)
			# MSYS2/Cygwin doesn't need elevation.
			"$@"
			;;
		*)
			# Find elevation tool.
			if command -v doas >/dev/null 2>&1; then
				doas "$@"
			elif command -v sudo >/dev/null 2>&1; then
				sudo "$@"
			else
				echo "Error: Cannot find doas nor sudo." >&2
				exit 1
			fi
			;;
	esac
}

mkdir -p build-binutils
cd build-binutils
../binutils-2.47/configure --target=$TARGET --prefix="$PREFIX" --with-sysroot --disable-nls --disable-werror
make -j${1:-$(nproc)}
do_as_root make install-strip
cd ..
