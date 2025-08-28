/* Linker script for a 64 KiB ROM mapped at physical 0x000F0000..0x000FFFFF
 * - .main  at 0x000F0000 (F000:0000)
 * - .reset at 0x000FFFF0 (F000:FFF0)  -- the x86 reset vector
 */
OUTPUT_FORMAT(elf32-i386)
OUTPUT_ARCH(i386)

MEMORY {
  rom (rx) : ORIGIN = 0x000F0000, LENGTH = 64K
}

SECTIONS
{
  /* Main code/data live from the start of the ROM */
  . = ORIGIN(rom);
  .main  . : {
    *(.main)
    *(.rodata*)
    *(.data*)
  } > rom

  /* Place the reset stub exactly at the final 16 bytes */
  . = ORIGIN(rom) + LENGTH(rom) - 16;
  .reset . : {
    *(.reset)
  } > rom

  /DISCARD/ : {
    *(.comment*)
    *(.eh_frame*)
    *(.note*)
    *(.dbg*)
  }
}
