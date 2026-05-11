cmake_minimum_required(VERSION 3.10)

set(CMAKE_TOOLCHAIN_FILE ${CMAKE_SOURCE_DIR}/toolchain/riscv64-toolchain.cmake)
project(os LANGUAGES C ASM)

# Default to Debug build for bare-metal debugging
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Debug CACHE STRING "Build type" FORCE)
endif()

# Additional C flags
set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -g -O0 -Wall -Wno-builtin-declaration-mismatch")
set(CMAKE_ASM_FLAGS "${CMAKE_ASM_FLAGS} -g")

add_subdirectory(sbi)
add_subdirectory(kernel)

set(QEMU qemu-system-riscv64)
set(QEMU_FLAGS -nographic -machine virt -m 128M)
set(QEMU_BIOS -bios ${CMAKE_BINARY_DIR}/sbi/sbi.bin)
set(QEMU_KERNEL -device loader,file=${CMAKE_BINARY_DIR}/kernel/kernel.bin,addr=0x80200000)

# Run target: run QEMU with SBI + kernel
add_custom_target(run
    COMMAND ${QEMU} ${QEMU_FLAGS} ${QEMU_BIOS} ${QEMU_KERNEL}
    DEPENDS sbi.elf kernel.elf
    COMMENT "Running QEMU with SBI and kernel"
)

# Debug target: run QEMU with GDB server (-s -S)
add_custom_target(debug
    COMMAND ${QEMU} ${QEMU_FLAGS} ${QEMU_BIOS} ${QEMU_KERNEL} -s -S
    DEPENDS sbi.elf kernel.elf
    COMMENT "Starting QEMU GDB server on port 1234"
)
