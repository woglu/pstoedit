# Building and running pstoedit on macOS

The packages are installed with [Homebrew](https://brew.sh). Homebrew installs below
`/opt/homebrew` on Apple Silicon and below `/usr/local` on Intel Macs. The commands
below use `$(brew --prefix)` so that they work for both.
The build described here is also what the macOS job in `.github/workflows/c-cpp.yml` does.

# Basics for building and running
```bash
brew install autoconf automake libtool pkg-config autoconf-archive ghostscript
```
You also need the Xcode command line tools (`xcode-select --install`) for the C++ compiler and `make`.

# For enabling some optional drivers
```bash
brew install libzip        # PPTX (PowerPoint) driver
brew install imagemagick   # Magick++ based drivers
brew install plotutils     # libplot based drivers
```
I am not aware of a Homebrew package for libemf, so the EMF driver is not built on macOS.

# Build
```bash
sh autogen.sh
./configure CPPFLAGS="-I$(brew --prefix)/include" LDFLAGS="-L$(brew --prefix)/lib"
make
make check      # optional, runs all examples with all drivers
make install
```
`CPPFLAGS` and `LDFLAGS` let configure find the libraries installed by Homebrew. The configure script
prints which optional drivers were enabled.
`autogen.sh` knows about the Homebrew layout: it uses `glibtoolize` (that is how `libtoolize` is called
by Homebrew) and finds the m4 files below the Homebrew prefix.

The documentation is only built if `pdflatex` is found. If it is not found, no documentation is
generated, which is not an error.

# Optional - for `make check`
macOS has no `timeout` command. `test/runtests.sh` uses it, if it exists, to stop hanging runs.
Homebrew provides it as `gtimeout`:
```bash
brew install coreutils
mkdir -p "$HOME/bin"
ln -sf "$(brew --prefix coreutils)/bin/gtimeout" "$HOME/bin/timeout"
export PATH="$HOME/bin:$PATH"
```
