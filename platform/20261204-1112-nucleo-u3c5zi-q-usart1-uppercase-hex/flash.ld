ENTRY(reset_handler)

MEMORY {
    FLASH (rx) : ORIGIN = 0x08000000, LENGTH = 2048K
    SRAM1 (rw) : ORIGIN = 0x20000000, LENGTH = 192K
}

stack_top = ORIGIN(SRAM1) + LENGTH(SRAM1);

SECTIONS {
    .vectors : { KEEP(*(.vectors)) } > FLASH
    .text : { *(.text .text.*) } > FLASH
    .payload : { *(.rodata.bundled_bytes) } > FLASH
    .rodata : { *(.rodata .rodata.*) } > FLASH

    .data : { *(.data .data.* .sdata .sdata.*) } > SRAM1 AT> FLASH
    .bss (NOLOAD) : { *(.bss .bss.* .sbss .sbss.*) *(COMMON) } > SRAM1
    ASSERT(SIZEOF(.data) == 0 && SIZEOF(.bss) == 0,
           "The reset handler requires no writable static storage")
}
