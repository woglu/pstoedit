EXTRA_DIST = runtests.sh lsan.supp golden

# runs all examples with all drivers; see runtests.sh
TESTS = runtests.sh
AM_TESTS_ENVIRONMENT = top_srcdir='$(abs_top_srcdir)'; top_builddir='$(abs_top_builddir)'; export top_srcdir top_builddir;

clean-local:
	rm -rf tmp
