#!/bin/sh
set -eu

# Use a clean Debian 12 x86_64 build environment with the documented dependencies.
kit=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
source_dir="$kit"
work=$(realpath -m "${SRB2_BUILD_DIR:-"$HOME/srb2-v171-linux-build"}")
jobs=${BUILD_JOBS:-6}
prefix="$work/deps"
package="$work/package"
name=srb2-v1.7.1-linux-x86_64

# SDL3 builds include GME and OpenMPT by default.
if [ "${1:-}" = --full-music ]; then
    shift
fi

mkdir -p "$work" "$package/lib" "$package/licenses"
chmod +x "$source_dir/comptime.sh"
tar -xf "$kit/Dependencies/SDL3-3.4.22.tar.gz" -C "$work"
tar -xf "$kit/Dependencies/SDL3_mixer-3.2.6.tar.gz" -C "$work"
cmake -S "$work/SDL3-3.4.22" -B "$work/sdl-build" -G Ninja -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$prefix" -DCMAKE_INSTALL_LIBDIR=lib \
    -DSDL_SHARED=ON -DSDL_STATIC=OFF -DSDL_TEST_LIBRARY=OFF
cmake --build "$work/sdl-build" --target install --parallel "$jobs"
cmake -S "$work/SDL3_mixer-3.2.6" -B "$work/mixer-build" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="$prefix" \
    -DCMAKE_INSTALL_PREFIX="$prefix" -DCMAKE_INSTALL_LIBDIR=lib \
    -DBUILD_SHARED_LIBS=ON -DSDLMIXER_VENDORED=OFF -DSDLMIXER_EXAMPLES=OFF \
    -DSDLMIXER_MIDI=ON -DSDLMIXER_MIDI_TIMIDITY=ON -DSDLMIXER_MIDI_FLUIDSYNTH=OFF
cmake --build "$work/mixer-build" --target install --parallel "$jobs"

make -C "$source_dir/src" -j"$jobs" all LINUX64=1 X86_64=1 SDL=1 SDL3_MIDI=1 \
    RELAXWARNINGS=1 EXENAME="$name" DBGNAME="$name.debug" \
    "bin=$work/bin" "makedir=$work/objects" "SDL_CFLAGS=-I$prefix/include" \
    "SDL_LDFLAGS=-L$prefix/lib -lSDL3_mixer -lSDL3" \
    "MINIUPNPC_LDFLAGS=$(pkg-config --variable=libdir miniupnpc)/libminiupnpc.a" \
    "LDFLAGS=-Wl,-rpath,'\$\$ORIGIN/lib'" "$@"

install -m 755 "$work/bin/$name" "$package/$name"
install -m 644 "$work/bin/$name.debug" "$package/$name.debug"
install -m 755 "$kit/launch-srb2.sh" "$package/launch-srb2.sh"
install -m 644 "$source_dir/LICENSE" "$package/LICENSE.txt"
install -m 644 "$kit/PLAYING.md" "$package/PLAYING.md"
install -m 644 "$prefix/lib/libSDL3.so.0" "$package/lib/libSDL3.so.0"
install -m 644 "$prefix/lib/libSDL3_mixer.so.0" "$package/lib/libSDL3_mixer.so.0"
install -m 644 "$prefix/share/licenses/SDL3/LICENSE.txt" "$package/licenses/SDL3.txt"
install -m 644 "$prefix/share/licenses/SDL3_mixer/LICENSE.txt" "$package/licenses/SDL3_mixer.txt"
strip --strip-debug "$package/$name"
tar -czf "$work/SRB2-Linux-x86_64-V1.7.1.tar.gz" -C "$package" .
