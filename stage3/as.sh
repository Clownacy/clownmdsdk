#!/usr/bin/env bash

export PREFIX="/opt/clownmdsdk"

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

mkdir -p build
cmake -B build asl-releases -DCMAKE_BUILD_TYPE=Release -DCMAKE_INTERPROCEDURAL_OPTIMIZATION=ON -DCMAKE_INSTALL_PREFIX=$PREFIX
cmake --build build --config Release --parallel ${1:-$(nproc)}
do_as_root cmake --install build --config Release --prefix $PREFIX --strip
