# Minimal x86 BIOS ROM (QEMU) — "hello" demo

This repo reproduces the core outcome from the video **“Making Simple BIOS From Scratch (x86)”**: a tiny BIOS ROM that, when used with QEMU, prints **`hello`** to the console right after CPU reset.

## What this actually is

- A **64 KiB ROM image** mapped to physical `0x000F0000..0x000FFFFF` (segment `F000h`), with the **reset vector** code placed at `F000:FFF0` (the last 16 bytes).
- The reset stub does a **far jump** into our main 16-bit real‑mode code at `F000:0000`.
- Output is done via **serial (COM1 @ 0x3F8)**, so you can see text in your terminal with `-serial stdio`. There’s also an optional **VGA text mode** path you can enable.

> Note: Because *you* are the BIOS, there are no BIOS INT services to call. We either write to serial I/O ports directly or to VGA text memory.

## Prerequisites

- Linux/macOS/WSL
- **GNU binutils** (`as`, `ld`, `objcopy`) that can target 32‑bit i386
- **QEMU** (`qemu-system-i386`)

Check:
```bash
as --version
ld --version
objcopy --version
qemu-system-i386 --version
```

## Build & run

```bash
# build
make

# run (serial output to your terminal)
make run
# or equivalently:
qemu-system-i386 -bios bios.rom -serial stdio
```

Expected output in your terminal:
```
hello
```

## How it works (quick tour)

1. **Linker layout** (`bios.ld`)
   - Defines a 64 KiB ROM region starting at **0x000F0000**.
   - Places `.main` at **0x000F0000** and `.reset` at **0x000FFFF0** (the reset vector).

2. **Reset stub** (`.reset` section in `bios.S`)
   - CPU starts at `CS:IP = F000:FFF0`.
   - Executes a **far jump** to `F000:init` in `.main`.

3. **Main init** (`.main` section in `bios.S`)
   - Switches to a tiny stack, sets `DS=CS` so we can access our ROM data.
   - Initializes **COM1** for 115200 8‑N‑1 and polls **LSR** to transmit bytes.
   - Sends the zero‑terminated string `hello\r\n`, then halts forever.

4. **Binary image**
   - `objcopy` converts the ELF into a **flat binary** (`bios.rom`) and fills gaps with `0xFF`, as typical for ROMs.

## Optional: VGA text instead of serial

If you prefer to see `hello` in the QEMU graphics window (text mode), build with a preprocessor define:

```bash
# one-liner (requires /bin/sh supporting process substitution)
make clean
CPP="cpp -DUSE_VGA" as --32 -o bios.o <(cpp -P -DUSE_VGA bios.S)
ld -m elf_i386 -T bios.ld -nostdlib -o bios.elf bios.o
objcopy -O binary --gap-fill=0xFF bios.elf bios.rom
qemu-system-i386 -bios bios.rom
```

Or use the `run-vga` target in the Makefile (works on bash-like shells).

## Files

- `bios.S` — 16‑bit real‑mode assembly; `.main` and `.reset` sections
- `bios.ld` — linker script: places `.main` at `F000:0000` and `.reset` at `F000:FFF0`
- `Makefile` — build (`bios.rom`) and run helpers
- `run.sh` — convenience wrapper: build + run with serial
- `.gitignore`

## Troubleshooting

- **No output?** Ensure you used `-serial stdio` and that you built the default (serial) path.
- **Permission denied on run.sh**: `chmod +x run.sh`
- **QEMU not found**: install `qemu-system-x86` (package name varies by distro).
- **binutils 32‑bit**: on some distros you may need `binutils`, `gcc-multilib`, or `build-essential` packages.

## License

Public domain / Unlicense — feel free to fork, modify, and use for learning.

