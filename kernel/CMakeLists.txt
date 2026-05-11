cmake_minimum_required(VERSION 3.10)

project(kernel LANGUAGES C ASM)

set(SOURCES
    asm_test1.s
    boot.s
    kernel.c
    uart.c
)

add_executable(kernel.elf ${SOURCES})
target_include_directories(kernel.elf PRIVATE ../inc)
target_link_options(kernel.elf PRIVATE -T ${CMAKE_CURRENT_SOURCE_DIR}/linker.ld)

# objcopy to create binary
add_custom_command(TARGET kernel.elf POST_BUILD
    COMMAND ${CMAKE_OBJCOPY} -O binary kernel.elf kernel.bin
    COMMENT "Generating kernel.bin from kernel.elf"
)
