#!/bin/sh
#
# runs all .ps files from the examples directory with all available drivers
# all output goes to directory "tmp"
#
if ! test -d tmp; then
	mkdir tmp
fi
cd tmp
export LD_LIBRARY_PATH=../../src/.libs
export ASAN_OPTIONS=detect_leaks=1
export UBSAN_OPTIONS=print_stacktrace=1
# PROG=/mnt/f/sw/gstools/pstoedit.cur/x64/pstoedit.exe 
PROG=../../src/pstoedit
# DRIVERS=magick
DRIVERS=`$PROG -listdrivers | grep -v "symbolic name;" | grep -v "gs;" | awk -F ';' '{ print $1}'`

for format in $DRIVERS
do
	for file in ../../examples/*.ps 
	do
		echo "###### running $file with driver $format ######"
		$PROG -f $format $file `basename $file .ps`.$format
	done
done
