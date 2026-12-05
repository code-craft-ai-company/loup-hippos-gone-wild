#!/bin/bash
# Builds Hippos Gone Wild for Windows with a Loup checkout's self-hosted toolchain.
#   usage: LOUP_ROOT=C:/path/to/loup ./build.sh
# Output: target/hippos-gone-wild.exe (the build folder is target/build).
# Needs, in LOUP_ROOT: target/toolchain/{loup-build,loup-llvm,loup-llbe}.exe (packaging/windows/build-toolchain.ps1),
# and the loup.ui Win32 backend and loup.game packages (the game-engine branch). Override the toolchain folder with
# LOUP_TOOLCHAIN. llvm-mingw's clang must be on PATH, or in LLVM_MINGW_BIN (default: the llvm-mingw install under
# %LOCALAPPDATA%\Programs).
set -u
: "${LOUP_ROOT:?set LOUP_ROOT to a Loup checkout (Windows-style path, e.g. C:/Users/me/repos/loup)}"
HERE=$(cd "$(dirname "$0")" && pwd -W 2>/dev/null || pwd)
TC=${LOUP_TOOLCHAIN:-$LOUP_ROOT/target/toolchain}
B=$HERE/target/build
mkdir -p "$B"
cp "$HERE/src/main.lphc" "$B/main.lphc"
printf 'name = "hippos-gone-wild"\nversion = "0.1.0"\n\n[build]\nentry = "main.lphc"\nmode = "host.native"\n\n[permissions]\ngrant = ["ui", "ui.desktop"]\n' \
    > "$B/hippos-gone-wild.lppkg"
LLVM_MINGW_BIN=${LLVM_MINGW_BIN:-$(ls -d "${LOCALAPPDATA:-}"/Programs/llvm-mingw-*/bin 2>/dev/null | tail -1)}
[ -n "$LLVM_MINGW_BIN" ] && export PATH="$LLVM_MINGW_BIN:$PATH"
cd "$B" || exit 1
# Windows-style paths: a Git Bash /c/... path in LOUPPATH is not found
LOUP_LLVM=$TC/loup-llvm.exe LOUP_LLBE=$TC/loup-llbe.exe \
LOUP_HOSTED_RT=$LOUP_ROOT/source/runtime/tools/loup_build/hosted_runtime \
LOUPPATH="$LOUP_ROOT/source/runtime;$LOUP_ROOT/source/packages;$HERE/src" \
    "$TC/loup-build.exe" . --target native --no-cache -o hippos-gone-wild.exe || exit $?
cp hippos-gone-wild.exe "$HERE/target/hippos-gone-wild.exe"
echo "built $HERE/target/hippos-gone-wild.exe"
