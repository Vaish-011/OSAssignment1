#!/usr/bin/env bash
set -euo pipefail
make
qemu-system-i386 -bios bios.rom -serial stdio
