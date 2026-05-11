SECTIONS
{
	. = 0x80200000,

	.text.boot : { *(.text.boot) }
	.text : { *(.text) }

	. = ALIGN(0x8);
	__init_array_start = .;
	.init.array : {
		*(SORT(.init.array.*))
	}
	__init_array_end = .;

	.rodata : { *(.rodata) }
	.data : { *(.data) }
	. = ALIGN(0x8);
	bss_begin = .;
	.bss : { *(.bss*) }
	bss_end = .;
}
