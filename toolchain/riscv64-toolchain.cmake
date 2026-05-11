# RISC-V 64-bit bare-metal cross-compilation toolchain

set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR riscv64)

# Cross compilers
set(CMAKE_C_COMPILER riscv64-linux-gnu-gcc)
set(CMAKE_CXX_COMPILER riscv64-linux-gnu-g++)
set(CMAKE_ASM_COMPILER riscv64-linux-gnu-gcc)
set(CMAKE_AR riscv64-linux-gnu-ar)
set(CMAKE_OBJCOPY riscv64-linux-gnu-objcopy)
set(CMAKE_OBJDUMP riscv64-linux-gnu-objdump)
set(CMAKE_RANLIB riscv64-linux-gnu-ranlib)

# Architecture flags (applied to both C and ASM via gcc driver)
set(CMAKE_C_FLAGS_INIT "-mcmodel=medany -mabi=lp64 -march=rv64imafd -fno-PIE -fno-omit-frame-pointer -Wno-builtin-declaration-mismatch -save-temps=obj -Wall")
set(CMAKE_ASM_FLAGS_INIT "-mabi=lp64 -march=rv64imafd")

# Use ld directly as the linker (not gcc frontend) to match manual build
set(CMAKE_LINKER riscv64-linux-gnu-ld)
set(CMAKE_C_LINK_EXECUTABLE "<CMAKE_LINKER> <LINK_FLAGS> <OBJECTS> -o <TARGET> <LINK_LIBRARIES>")

# Bare-metal: no standard libraries
set(CMAKE_C_STANDARD_LIBRARIES "")

# Use static library for compiler tests (bare metal cannot run executables)
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)
