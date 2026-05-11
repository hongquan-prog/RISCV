cmake_minimum_required(VERSION 3.10)

project(sbi LANGUAGES C ASM)

set(SOURCES
    sbi_boot.s
    sbi_main.c
)

set(QEMU_FLAGS "-nographic -machine virt -m 128M")
set(QEMU_BIOS "-bios mysbi.bin  -device loader,file=benos.bin,addr=0x80200000")

add_executable(sbi.elf ${SOURCES})
target_include_directories(sbi.elf PRIVATE ../inc)

# Copy sbi_base.ld to build dir so the linker can find it via INCLUDE
file(COPY ${CMAKE_CURRENT_SOURCE_DIR}/sbi_base.ld DESTINATION ${CMAKE_CURRENT_BINARY_DIR})
target_link_options(sbi.elf PRIVATE -T ${CMAKE_CURRENT_SOURCE_DIR}/sbi_linker.ld)

# objcopy to create binary
add_custom_command(TARGET sbi.elf POST_BUILD
    COMMAND ${CMAKE_OBJCOPY} -O binary sbi.elf sbi.bin
    COMMENT "Generating sbi.bin from sbi.elf"
)


