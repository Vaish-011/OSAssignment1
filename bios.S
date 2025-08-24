/* 
 * Minimal x86 "BIOS" ROM that prints "hello" on serial (COM1) in QEMU.
 * CPU starts at reset vector F000:FFF0; a far jump redirects to `init`.
 * Build: make
 * Run:   make run   (opens serial on your terminal via -serial stdio)
 */
 
/* Assemble in 16-bit mode */
    .code16

/* ------------------------------
 * MAIN CODE placed at 0xF000:0000
 * ------------------------------ */
    .section .main, "ax", @progbits
    .globl init

init:
    cli

    /* Set up segments and a tiny stack */
    xor     %ax, %ax
    mov     %ax, %ss
    mov     $0x7000, %sp

    /* DS = CS (so we can address our ROM-resident data) */
    push    %cs
    pop     %ds
    mov     %ds, %es

#ifndef USE_VGA
/* ============ SERIAL (COM1 @ 0x3F8) ============
 * Configure 115200 8N1 and poll THR empty to transmit bytes.
 */
    /* Base I/O for COM1 */
    mov     $0x3F8, %dx           /* DX = base port */

    /* Disable interrupts */
    xor     %ax, %ax
    out     %al, %dx+1            /* IER = 0 */

    /* Enable DLAB to set divisor */
    mov     $0x80, %al
    out     %al, %dx+3            /* LCR DLAB=1 */

    /* Divisor = 1 -> 115200 baud */
    mov     $0x01, %al
    out     %al, %dx+0            /* DLL */
    xor     %al, %al
    out     %al, %dx+1            /* DLM */

    /* 8 bits, no parity, 1 stop (DLAB=0) */
    mov     $0x03, %al
    out     %al, %dx+3            /* LCR */

    /* Modem Control: set DTR (bit0) + RTS (bit1) */
    mov     $0x03, %al
    out     %al, %dx+4            /* MCR */

    /* Print the zero-terminated string at [hello] */
    lea     hello, %si
.print_next:
    lodsb                         /* AL = [DS:SI], SI++ */
    test    %al, %al
    jz      .done
.wait_thre:
    in      %dx+5, %al            /* LSR */
    test    $0x20, %al            /* THR empty? */
    jz      .wait_thre
    mov     -1(%si), %al          /* reload char */
    out     %al, %dx+0            /* THR */
    jmp     .print_next

#else
/* ============ VGA TEXT MODE (0xB800:0000) ============
 * Directly write "hello" with light-grey-on-black attribute 0x07.
 */
    mov     $0xB800, %ax
    mov     %ax, %es
    xor     %di, %di

    lea     hello, %si
.vga_loop:
    lodsb
    test    %al, %al
    jz      .done
    stosb                         /* write char */
    mov     $0x07, %al
    stosb                         /* write attribute */
    jmp     .vga_loop
#endif

.done:
    /* Halt forever */
.hang:
    hlt
    jmp     .hang

hello:
    .ascii  "hello\r\n"
    .byte   0x00


/* ----------------------------------------------
 * RESET VECTOR STUB placed at 0xF000:FFF0 (16B)
 * ---------------------------------------------- */
    .section .reset, "ax", @progbits
    /* The CPU starts at F000:FFF0; do a far jump into our main code. */
    ljmp    $0xF000, $init

    /* Pad to 16 bytes if needed */
    .balign 16, 0x90
