OUTPUT_ARCH("riscv")
ENTRY(_start)

MEMORY
{
  GPU_RAM (rwx) : ORIGIN = 0x81000000, LENGTH = 0x00FB0000
}

SECTIONS
{
  . = 0x81000000;

  .init : {
    KEEP(*(.init))
  } > GPU_RAM

  .text.trampoline 0x81000100 : {
    KEEP(*(.text.trampoline))
  } > GPU_RAM

  .text : {
    *(.text .text.*)
  } > GPU_RAM

  .rodata : ALIGN(16) {
    *(.rodata .rodata.*)
    *(.srodata .srodata.*)
  } > GPU_RAM

  .data : ALIGN(16) {
    *(.data .data.*)
    . = ALIGN(8);
    PROVIDE(__global_pointer$ = . + 0x800);
    *(.sdata .sdata.*)
  } > GPU_RAM

  .bss : ALIGN(16) {
    PROVIDE(__bss_start = .);
    *(.sbss .sbss.*)
    *(.bss .bss.*)
    *(COMMON)
    . = ALIGN(16);
    PROVIDE(__bss_end = .);
  } > GPU_RAM

  PROVIDE(_end = .);
}
