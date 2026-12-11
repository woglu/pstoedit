#!/bin/sh
#
# run configure with ASAN and UBSAN enabled. So pstoedit will be compiled using those
# sanitizers. This binary is useful in combination with the runall.sh script in the
# test directory. It is not intended for installation.
#
./configure --disable-docs "$@" \
  CXXFLAGS="-g -O1 -fsanitize=address,undefined -fno-omit-frame-pointer -Wall -Wextra" \
  LDFLAGS="-fsanitize=address,undefined"
