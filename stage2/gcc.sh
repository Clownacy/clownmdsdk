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

# Fix compatibility with Clang on Windows.
patch -sNd gcc-16.2.0 -p1 < FixMinGWClang.patch

# Replace the god-awful stock ABI with a custom one that passes arguments in registers.
patch -sNd gcc-16.2.0 -p1 < NewABI.patch

mkdir -p build-gcc
cd build-gcc
../gcc-16.2.0/configure --target=$TARGET --prefix="$PREFIX" --disable-nls --enable-languages=c,c++ --without-headers --disable-multilib --with-cpu=68000 --disable-hosted-libstdcxx
make all-gcc -j${1:-$(nproc)}
make all-target-libgcc -j${1:-$(nproc)}
make all-target-libstdc++-v3 -j${1:-$(nproc)}
do_as_root make install-strip-gcc
do_as_root make install-strip-target-libgcc
do_as_root make install-strip-target-libstdc++-v3
cd ..

# Work-around a dumb GCC bug.
do_as_root patch -sNd $PREFIX/$TARGET/include/c++/16.2.0 -p1 < DisableBrokenOptional.patch
