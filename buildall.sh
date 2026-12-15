#!/bin/bash -ex

mkdir -p build
cd build
wget -nc https://download.savannah.gnu.org/releases/tinycc/tcc-0.9.27.tar.bz2
wget -nc https://ftp.gnu.org/gnu/mes/mes-0.26.tar.gz
rm -rf tcc-0.9.27 mes-0.26 sysroot*
tar xfa tcc-0.9.27.tar.bz2
tar xfa mes-0.26.tar.gz

# build normal
SYSROOT=sysroot0 CC=gcc ../build-tcc.sh
SYSROOT=sysroot1a CC="$(pwd)"/sysroot0/bin/tcc ../build-tcc.sh
SYSROOT=sysroot1 CC="$(pwd)"/sysroot1a/bin/tcc ../build-tcc.sh
SYSROOT=sysroot1 CC="$(pwd)"/sysroot1/bin/tcc OUTNAME=tcc2 ../build-tcc.sh
diff sysroot1/bin/tcc sysroot1/bin/tcc2

patch -p1 <../tcc-nofloat.patch

#verify normal
SYSROOT=sysroot1 CC="$(pwd)"/sysroot1/bin/tcc OUTNAME=tcc3 ../build-tcc.sh
diff sysroot1/bin/tcc sysroot1/bin/tcc3

# build nofloat and verify
SYSROOT=sysrootnf0 CC="$(pwd)"/sysroot1/bin/tcc TCC_FLAGS="-D CONFIG_TCC_NO_FLOAT_SUPPORTED=1 -D CONFIG_TCC_NO_FLOAT_NEEDED=1" ../build-tcc.sh
SYSROOT=sysrootnf1 CC="$(pwd)"/sysrootnf0/bin/tcc TCC_FLAGS="-D CONFIG_TCC_NO_FLOAT_SUPPORTED=1 -D CONFIG_TCC_NO_FLOAT_NEEDED=1" ../build-tcc.sh
SYSROOT=sysrootnf1 CC="$(pwd)"/sysrootnf1/bin/tcc OUTNAME=tcc2 TCC_FLAGS="-D CONFIG_TCC_NO_FLOAT_SUPPORTED=1 -D CONFIG_TCC_NO_FLOAT_NEEDED=1" ../build-tcc.sh
diff sysrootnf1/bin/tcc sysrootnf1/bin/tcc2

#bootstrap back to normal
SYSROOT=sysrootb1 CC="$(pwd)"/sysrootnf1/bin/tcc CFLAGS="-D CONFIG_TCC_NO_FLOAT_HEADERS=1" TCC_FLAGS="-D CONFIG_TCC_NO_FLOAT_NEEDED=1 -D CONFIG_TCC_NO_FLOAT_LITERALS_SUPPORTED=1" ../build-tcc.sh
SYSROOT=sysrootb2 CC="$(pwd)"/sysrootb1/bin/tcc TCC_FLAGS="-D CONFIG_TCC_NO_FLOAT_LITERALS_NEEDED=1" ../build-tcc.sh
SYSROOT=sysrootb3 CC="$(pwd)"/sysrootb2/bin/tcc ../build-tcc.sh

# verify
SYSROOT=sysroot1 CC="$(pwd)"/sysrootb3/bin/tcc OUTNAME=tcc3 ../build-tcc.sh
diff sysroot1/bin/tcc sysroot1/bin/tcc3

echo All ok