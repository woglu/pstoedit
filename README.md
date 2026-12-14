# pstoedit

pstoedit - translates PostScript graphics into other vector formats.
Emphasis is on **vector** formats. There are many other tools based on pure raster image formats but conversion to vector formats retaining high level vector information is more complex and not many tools are available for this type of conversion.

The architecture of pstoedit consists of a PostScript frontend which
needs to call a PostScript interpreter like Ghostscript and the
individual backends which are plugged into a kind of framework.

This framework can be used independently from the PostScript frontend
from any other program. The framework provides a uniform interface to
all different backends. Get in contact with the author if you need
more information on how to use this framework.

pstoedit works reasonable with PostScript files containing
* line drawings
* text with standard fonts

Try to run it on some examples from the examples directory.
```bash
pstoedit -f svg examples/illusion.ps illusion.svg
```

Since version 4.0, there is also a GUI for pstoedit - PstoeditQtGui

Some features that are not supported by every backend of pstoedit:
* bitmap images (just for some backends and only a subset of the PostScript image operators)
* general fill patterns
* clipping (only partially via the -sclip option)


## Dependencies
### Build time Dependencies

The configure script checks for the availability of several third party components and configures the build process accordingly. The following components are being checked:

* pdflatex for the generation of the manual - Recommended. If not available, no documentation will be generated.
* libplot and libplotter for using the additional backends provided by those libs (apt name libplot-dev, openSUSE name plotutils-devel) - Optional. When available adds a bunch of more backend options via the libplotter.
* QT for GUI - Optional
* libzip for ppt backend (apt name libzip-dev, openSUSE name libzip-devel) - Optional. When available the PPTX (PowerPoint) backend is enabled.
* libemf for enhanced windows metafiles (apt name libemf-dev, openSUSE name libEMF-devel) - Optional. Needed for the EMF backend.
* ImageMagick/GraphicsMagick for Magic drivers - Optional. Provides access to drivers provided by ImageMagick/GraphicsMagick.

see also the recommended packages for [Linux](doc/pstoedit.linux.prerequisites.md) and [macOS](doc/pstoedit.macos.prerequisites.md)


### Run time Dependencies

The most important one is GhostScript. You need a working installation of this PostScript interpreter.

## Installation
### Installation in Linux

To build pstoedit from source code run
```bash
  sh autogen.sh
  ./configure
  make; make install
```
from the root directory of the project.
The first command will first update all the autotools related files needed by the subsequent configure and make.
pstoedit still uses the classical autotools instead of Cmake and the like.

### Installation in macOS

Install the prerequisites with Homebrew (see [recommended packages](doc/pstoedit.macos.prerequisites.md)), then run
```bash
  sh autogen.sh
  ./configure CPPFLAGS="-I$(brew --prefix)/include" LDFLAGS="-L$(brew --prefix)/lib"
  make; make install
```
from the root directory of the project.

### Cleanup after build

After a full build you can use the following steps to remove all the files which were generated during the build.
```bash
  make clean
  sh rm_generated.sh
```

### Installation in Windows

```sh
  winget install pstoedit
```

So far only a binary is provided for Windows despite the availability of the source code. This is because the provided binary is based on several third party libraries and building them upfront is sometimes quite complex.
## License

[GNU GPLv2](https://choosealicense.com/licenses/gpl-2.0/)

## Test

You can run some examples provided in the examples directory.

### Running all examples with all drivers

`make check` runs the script `test/runtests.sh`. It converts every .ps file from the examples directory with
every driver that was built into pstoedit and reports drivers that fail, time out or (see below) trigger a sanitizer report.
Drivers that cannot be created on the current platform are reported as skipped.
The output files and one log file per run are written to `test/tmp`.

You can also start the script directly (from any directory), e.g.
```bash
test/runtests.sh                  # all drivers, in parallel
test/runtests.sh -j 4 -t 60 svg   # only the svg driver, 4 runs in parallel, 60 seconds per run
RUNALL_DRIVERS="svg emf" make check
```
The script exits with a non-zero status if any run failed.

### Sanitizers

For an intensive test you can build pstoedit with ASAN and UBSAN (address and undefined behavior sanitizer) enabled.
The script `configure.for_sanitizers.sh` runs the configure step with the needed compiler flags.
It is best to do this in a separate copy or build directory, because the result is not meant for installation:
```bash
sh autogen.sh
sh configure.for_sanitizers.sh
make
make check
```
Any ASAN, LSAN or UBSAN report during `make check` is treated as a failure.
The complete log of a failed run is available in `test/tmp/log`.
The same two jobs (normal build and sanitizer build) are run by the GitHub workflow in `.github/workflows`.

## Extending pstoedit

To implement a new backend you can start from drvsampl.cpp.
Please don't forget to send any new backend that might be of interest
for others as well to the author (wglunz35_AT_pstoedit.net) so that
it can be incorporated into future versions of pstoedit. Such
new backends will then be available with the GPL as well.

## Acknowledgements

See manual page in [pstoedit.htm](http://www.pstoedit.com/pstoedit.htm) and the [changelog.htm](http://www.pstoedit.com/changelog.htm) for a list of contributors.


## Web site

See here for more information - [pstoedit.com](https://pstoedit.com/).

## Support

For support, email wglunz35_AT_pstoedit.net.

If you want to support the development of pstoedit any further or just find the program very useful consider a small donation.
