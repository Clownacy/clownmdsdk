export PREFIX="/opt/clownmdsdk"
export TARGET=m68k-elf
export PATH="$PREFIX/bin:$PATH"

# Fix compatibility with Clang on Windows.
patch -sNd gcc-16.2.0 -p1 < FixMinGWClang.patch

# Replace the god-awful stock ABI with a custom one that passes arguments in registers.
patch -sNd gcc-16.2.0 -p1 < NewABI.patch

mkdir -p build-gcc
cd build-gcc
../gcc-16.2.0/configure --target=$TARGET --prefix="$PREFIX" --disable-nls --enable-languages=c,c++ --without-headers --disable-multilib --with-cpu=68000 --disable-hosted-libstdcxx
make all-gcc
make all-target-libgcc
make all-target-libstdc++-v3
make install-strip-gcc
make install-strip-target-libgcc
make install-strip-target-libstdc++-v3
cd ..

# Work-around a dumb GCC bug.
patch -sNd $PREFIX/$TARGET/include/c++/16.2.0 -p1 < DisableBrokenOptional.patch
