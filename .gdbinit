# GDB init for RISC-V bare-metal debugging

set architecture riscv:rv64
set breakpoint pending on
set print pretty on
set disassemble-next-line on
display/i $pc
