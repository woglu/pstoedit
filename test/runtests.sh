#!/bin/sh
#
# Runs every .ps file from the examples directory through every driver that is
# built into pstoedit and reports problems. Meant to be used with a normal build
# and, even more useful, with a build made by configure.for_sanitizers.sh.
#
# usage: runall.sh [-j jobs] [-t seconds] [driver ...]
#   -j jobs      number of runs in parallel (default: number of CPUs)
#   -t seconds   time limit per single run (default: 120)
#   driver ...   only test these drivers (default: all drivers). Alternatively
#                set the environment variable RUNALL_DRIVERS, e.g. for make check.
#
# Every run is classified as
#   OK         exit code 0 and no sanitizer report
#   SKIPPED    the driver could not be created here (e.g. Windows-only driver)
#   FAILED     exit code != 0
#   TIMEOUT    the run did not finish within the time limit
#   SANITIZER  ASAN/LSAN/UBSAN report found in the output of the run
# The exit code of this script is 1 if there was any FAILED, TIMEOUT or SANITIZER
# run, otherwise 0. Output files go to tmp/out/<driver>/, logs to tmp/log/
# (both below the current directory; some drivers write extra files there).
#
# When started by "make check" the variables top_srcdir and top_builddir are
# provided by make. When started by hand, run it from anywhere - the paths are
# derived from the location of this script.

# --- single run (called via xargs) ------------------------------------------
if [ "$1" = "--one" ]; then
	d=$2
	f=$3
	n=`basename "$f" .ps`
	mkdir -p "$RUNTMP/out/$d"
	log="$RUNTMP/log/$d.$n.log"
	# some drivers write additional files (e.g. images) to the current directory
	cd "$RUNTMP/out/$d" || exit 2
	$TIMEOUT_CMD "$PROG" -fakedateandversion -f "$d" "$f" "$n.$d" >"$log" 2>&1
	rc=$?
	if [ $rc -eq 124 ] && [ -n "$TIMEOUT_CMD" ]; then
		status=TIMEOUT
	elif grep -q -E "runtime error:|AddressSanitizer|LeakSanitizer|UndefinedBehaviorSanitizer" "$log"; then
		status=SANITIZER
	elif grep -q "Creation of driver failed" "$log"; then
		status=SKIPPED
	elif [ $rc -ne 0 ]; then
		status=FAILED
	elif [ -f "nocheck$GOLDEN/$n.$d" ] ; then
		# we have a result to compare against
		cmp "$GOLDEN/$n.$d" "$n.$d"  >> "$log" 2>&1
		rc=$?
		if [ $rc -ne 0 ]; then
			status=FAILED_AGAINST_GOLDEN
			#diff "$GOLDEN/$n.$d" "$n.$d" 
		else
			status=OK
		fi
	else
		status=OK
	fi
	echo "$status $d $n (exit code $rc)" >"$RUNTMP/status/$d.$n"
	exit 0
fi

# --- options -----------------------------------------------------------------
JOBS=`nproc 2>/dev/null || getconf _NPROCESSORS_ONLN 2>/dev/null || echo 1`
TMO=120
while getopts "j:t:" opt; do
	case $opt in
		j) JOBS=$OPTARG ;;
		t) TMO=$OPTARG ;;
		*) echo "usage: $0 [-j jobs] [-t seconds] [driver ...]" >&2; exit 2 ;;
	esac
done
shift `expr $OPTIND - 1`

# --- locate things -----------------------------------------------------------
SELF=`cd "\`dirname "$0"\`" && pwd`/`basename "$0"`
if [ -z "$top_builddir" ]; then
	cd "`dirname "$SELF"`" || exit 2
	top_builddir=..
	top_srcdir=..
fi
# absolute paths, because the single runs change their directory
top_builddir=`cd "$top_builddir" && pwd` || exit 2
top_srcdir=`cd "$top_srcdir" && pwd` || exit 2
PROG=${PROG:-$top_builddir/src/pstoedit}
EXAMPLES=$top_srcdir/examples
GOLDEN=$top_srcdir/test/golden
export GOLDEN
RUNTMP=`pwd`/tmp
if [ ! -x "$PROG" ]; then
	echo "$PROG not found - build pstoedit first" >&2
	exit 2
fi

TIMEOUT_CMD=
if command -v timeout >/dev/null 2>&1; then
	TIMEOUT_CMD="timeout $TMO"
fi

LD_LIBRARY_PATH="$top_builddir/src/.libs${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
ASAN_OPTIONS=${ASAN_OPTIONS:-detect_leaks=1}
UBSAN_OPTIONS=${UBSAN_OPTIONS:-print_stacktrace=1}
# known leaks in third party libraries (see lsan.supp for the reasons)
LSAN_OPTIONS=${LSAN_OPTIONS:-suppressions=$top_srcdir/test/lsan.supp:print_suppressions=0}
export PROG RUNTMP TIMEOUT_CMD LD_LIBRARY_PATH ASAN_OPTIONS UBSAN_OPTIONS LSAN_OPTIONS

if [ $# -gt 0 ]; then
	DRIVERS="$*"
elif [ -n "$RUNALL_DRIVERS" ]; then
	DRIVERS=$RUNALL_DRIVERS
else
	DRIVERS=`$PROG -listdrivers | grep -v "symbolic name;" | grep -v "gs;" | awk -F ';' '{ print $1}'`
fi

# --- run everything ----------------------------------------------------------
rm -rf "$RUNTMP"
mkdir -p "$RUNTMP/log" "$RUNTMP/status"

for d in $DRIVERS; do
	for f in "$EXAMPLES"/*.ps; do
		echo "$d $f"
	done
done | xargs -n 2 -P "$JOBS" sh "$SELF" --one

# --- summary -----------------------------------------------------------------
# Note: grep reads the status files directly (no "cat | grep -q"), because grep -q
# stops at the first match and a still writing cat would complain about a
# broken pipe when SIGPIPE is ignored (e.g. below make or in a CI environment).
echo "Summary (`ls "$RUNTMP/status" | wc -l` runs):"
cat "$RUNTMP"/status/* | cut -d' ' -f1 | sort | uniq -c
SKIPPED=`grep -h '^SKIPPED' "$RUNTMP"/status/* | cut -d' ' -f2 | sort -u`
if [ -n "$SKIPPED" ]; then
	echo "Skipped drivers (could not be created):" $SKIPPED
fi
BAD=`grep -h -E '^(FAILED|TIMEOUT|SANITIZER)' "$RUNTMP"/status/* | sort`
if [ -n "$BAD" ]; then
	NBAD=`printf '%s\n' "$BAD" | wc -l`
	echo "Problems (see $RUNTMP/log/<driver>.<example>.log):"
	printf '%s\n' "$BAD" | sed -n '1,40p'
	[ "$NBAD" -gt 40 ] && echo "... ($NBAD problems in total)"
	exit 1
fi
exit 0
