AS=as --32
LD=ld -m elf_i386
OBJCOPY=objcopy

CFLAGS=
LDFLAGS=-T bios.ld -nostdlib

all: bios.rom

bios.o: bios.S
	$(AS) -o $@ $<

bios.elf: bios.o bios.ld
	$(LD) $(LDFLAGS) -o $@ bios.o

bios.rom: bios.elf
	$(OBJCOPY) -O binary --gap-fill=0xFF $< $@

run: bios.rom
	qemu-system-i386 -bios bios.rom -serial stdio

run-vga: bios.rom
	# Rebuild with VGA path (define USE_VGA)
	$(MAKE) clean
	CPP="cpp -DUSE_VGA" $(AS) --32 -o bios.o <(cpp -P -DUSE_VGA bios.S)
	$(LD) $(LDFLAGS) -o bios.elf bios.o
	$(OBJCOPY) -O binary --gap-fill=0xFF bios.elf bios.rom
	qemu-system-i386 -bios bios.rom

clean:
	rm -f bios.o bios.elf bios.rom
