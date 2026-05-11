/* ASM initcall macros — included via .include */

.macro __do_initcall fn, section_name
    .pushsection \section_name, "a"
    .align 3
    .dword \fn
    .popsection
.endm

.macro initcall0 fn
    __do_initcall \fn, ".init.array.0"
.endm
.macro initcall1 fn
    __do_initcall \fn, ".init.array.1"
.endm
.macro initcall2 fn
    __do_initcall \fn, ".init.array.2"
.endm
.macro initcall3 fn
    __do_initcall \fn, ".init.array.3"
.endm
.macro initcall4 fn
    __do_initcall \fn, ".init.array.4"
.endm
.macro initcall5 fn
    __do_initcall \fn, ".init.array.5"
.endm
.macro initcall6 fn
    __do_initcall \fn, ".init.array.6"
.endm
.macro initcall7 fn
    __do_initcall \fn, ".init.array.7"
.endm
.macro initcall8 fn
    __do_initcall \fn, ".init.array.8"
.endm
.macro initcall9 fn
    __do_initcall \fn, ".init.array.9"
.endm
