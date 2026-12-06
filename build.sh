#!/bin/bash
# Builds Hippos Gone Wild for the machine it runs on: Windows (Win32 backend), Linux (Wayland, PipeWire sound) or
# macOS (AppKit, CoreAudio sound), with a Loup checkout's self-hosted toolchain.
#   usage: LOUP_ROOT=/path/to/loup ./build.sh [win32|wayland|macos]     (default: this machine's platform)
# Output: target/hippos-gone-wild[.exe] (the build folder is target/build).
#
# Needs, in LOUP_ROOT: a checkout carrying the loup.ui desktop backends and the loup.game packages (the game-engine
# branch), and its self-hosted toolchain (loup-build, loup-llvm, loup-llbe) in LOUP_TOOLCHAIN (default
# LOUP_ROOT/target/toolchain, then LOUP_ROOT/target/toolchain/bin, then PATH). On Windows, give Windows-style paths
# (C:/...) and have llvm-mingw's clang on PATH or in LLVM_MINGW_BIN; on Linux, clang (PipeWire is optional: the game
# loads it at start-up for sound).
set -u
: "${LOUP_ROOT:?set LOUP_ROOT to a Loup checkout}"
case "${1:-$(uname -s)}" in
  win32|MINGW*|MSYS*|CYGWIN*) PLAT=win32 ;;
  wayland|linux|Linux) PLAT=wayland ;;
  macos|Darwin) PLAT=macos ;;
  *) echo "unknown platform ${1:-$(uname -s)}: give win32, wayland or macos" >&2; exit 2 ;;
esac
if [ "$PLAT" = win32 ]; then
  HERE=$(cd "$(dirname "$0")" && pwd -W 2>/dev/null || pwd); SEP=';'; EXE=.exe
else
  HERE=$(cd "$(dirname "$0")" && pwd); SEP=':'; EXE=
fi
tool() {   # tool <name>: the toolchain's <name>
  local t
  for t in "${LOUP_TOOLCHAIN:-}" "$LOUP_ROOT/target/toolchain" "$LOUP_ROOT/target/toolchain/bin"; do
    [ -n "$t" ] && [ -x "$t/$1$EXE" ] && { echo "$t/$1$EXE"; return; }
  done
  command -v "$1" || { echo "no $1 in LOUP_TOOLCHAIN, LOUP_ROOT/target/toolchain or PATH" >&2; exit 1; }
}
OUT=$HERE/target
B=$OUT/build
rm -rf "$B"; mkdir -p "$B"
LP="$LOUP_ROOT/source/runtime$SEP$LOUP_ROOT/source/packages$SEP$HERE/src"
cp "$HERE/src/main_$PLAT.lphc" "$B/main.lphc"

if [ "$PLAT" = wayland ]; then
  # the Linux lane: loup-llvm (whole program, with the grant) and its companion C, linked by clang
  LLVM=$(tool loup-llvm)
  ( cd "$B" && LOUPPATH="$LP" "$LLVM" main.lphc p.ll grant=ui,ui.desktop ) || exit $?
  "$LLVM" --emit-companion "$B/comp.c" || exit $?
  # PipeWire is loaded when the game starts (tools/pipewire-shim.c), so the build links without it and the game runs
  # silently where it is missing
  "${LOUP_CLANG:-clang}" -O2 -w -o "$B/hippos-gone-wild" "$B/p.ll" "$B/comp.c" "$HERE/tools/pipewire-shim.c" \
    -lm -ldl || exit $?
else
  printf 'name = "hippos-gone-wild"\nversion = "0.1.0"\n\n[build]\nentry = "main.lphc"\nmode = "host.native"\n\n[permissions]\ngrant = ["ui", "ui.desktop"]\n' \
      > "$B/hippos-gone-wild.lppkg"
  if [ "$PLAT" = win32 ]; then
    LLVM_MINGW_BIN=${LLVM_MINGW_BIN:-$(ls -d "${LOCALAPPDATA:-}"/Programs/llvm-mingw-*/bin 2>/dev/null | tail -1)}
    [ -n "$LLVM_MINGW_BIN" ] && export PATH="$LLVM_MINGW_BIN:$PATH"
  fi
  # Windows-style paths on Windows: a Git Bash /c/... path in LOUPPATH is not found
  ( cd "$B" && LOUP_LLVM=$(tool loup-llvm) LOUP_LLBE=$(tool loup-llbe) \
      LOUP_HOSTED_RT=$LOUP_ROOT/source/runtime/tools/loup_build/hosted_runtime LOUPPATH="$LP" \
      "$(tool loup-build)" . --target native --no-cache -o "hippos-gone-wild$EXE" ) || exit $?
fi
cp "$B/hippos-gone-wild$EXE" "$OUT/hippos-gone-wild$EXE"
echo "built $OUT/hippos-gone-wild$EXE ($PLAT)"
