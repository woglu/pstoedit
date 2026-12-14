#!/bin/sh
set -e

# On macOS with Homebrew libtoolize is called glibtoolize and the m4 files of
# the installed packages are not below /usr/share/aclocal but below the Homebrew prefix.
if ! command -v libtoolize >/dev/null 2>&1 && command -v glibtoolize >/dev/null 2>&1; then
	LIBTOOLIZE=glibtoolize
	export LIBTOOLIZE
fi
if command -v brew >/dev/null 2>&1; then
	BREW_ACLOCAL="`brew --prefix`/share/aclocal"
	if [ -d "$BREW_ACLOCAL" ]; then
		ACLOCAL_PATH="$BREW_ACLOCAL${ACLOCAL_PATH:+:$ACLOCAL_PATH}"
		export ACLOCAL_PATH
	fi
fi

# find_m4 <file>: true if the m4 file is in one of the directories aclocal looks at
find_m4() {
	for dir in `aclocal --print-ac-dir 2>/dev/null` /usr/share/aclocal /usr/local/share/aclocal `echo "$ACLOCAL_PATH" | tr ':' ' '`; do
		if [ -f "$dir/$1" ]; then
			return 0
		fi
	done
	return 1
}

if ! find_m4 pkg.m4; then
	echo "Your system is missing pkg.m4"
	echo "Please install the pkg-config package"
	exit 1
fi

if ! find_m4 ax_cxx_compile_stdcxx_0x.m4; then
	echo "Your system is missing ax_cxx_compile_stdcxx_0x.m4"
	echo "Please install the autoconf-archive package"
	exit 1
fi

if [ ! -d m4 ]; then
	mkdir m4
fi

LANG=C
export LANG
autoreconf --force --install --warnings=all "$@"
