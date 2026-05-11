# CLAUDE.md

> **问题知识库**：`docs/issue/` 目录下记录了本项目已遇到并解决的兼容性问题和坑点。Claude 在排查故障时应优先阅读该目录下的所有文档，以避免重复踩坑。

## 项目概述

本项目是一个 **RISC-V 64 位裸机（bare metal）操作系统实验项目**，目标平台为 QEMU `virt` 机器。项目分为两部分：

1. **SBI (Supervisor Binary Interface)**：运行在 **M 模式（Machine Mode）**，作为固件/引导加载程序，入口地址 `0x80000000`。负责完成底层初始化后，切换到 S 模式并跳转到内核。
2. **Kernel**：运行在 **S 模式（Supervisor Mode）**，入口地址 `0x80200000`。目前包含 UART 串口输出和基础汇编测试。

## 项目结构

```
.
├── CMakeLists.txt                  # 根构建配置
├── toolchain/
│   └── riscv64-toolchain.cmake     # RISC-V 交叉编译工具链配置
├── inc/                            # 公共头文件
│   ├── asm/
│   │   ├── csr.h                   # CSR 寄存器读写宏与位域定义
│   │   └── uart.h                  # UART 寄存器定义（SBI 使用）
│   ├── io.h
│   └── uart.h                      # UART 驱动头文件（Kernel 使用）
├── sbi/                            # SBI 固件（M 模式）
│   ├── CMakeLists.txt
│   ├── sbi_boot.s                  # 启动汇编：关闭中断、设置栈、跳转到 sbi_main
│   ├── sbi_main.c                  # SBI 主程序：配置 MSTATUS、MEPC、STVEC，通过 mret 进入 S 模式
│   ├── sbi_linker.ld               # 链接器脚本（包含 sbi_base.ld）
│   └── sbi_base.ld                 # 内存布局定义（入口 0x80000000）
├── kernel/                         # 内核（S 模式）
│   ├── CMakeLists.txt
│   ├── boot.s                      # 启动汇编：关闭中断、设置栈、跳转到 kernel_main
│   ├── kernel.c                    # 内核主程序：初始化 UART，输出字符串，执行汇编测试
│   ├── uart.c                      # UART 驱动实现
│   ├── asm_test1.s                 # 汇编 load/store 测试
│   └── linker.ld                   # 链接器脚本（入口 0x80200000）
├── docs/                           # 文档与问题记录
│   └── issue/                      # 已解决的兼容性/坑点记录（启动时加载）
│       └── qemu-pmp-mret-compatibility.md
└── .vscode/
    └── launch.json                 # VS Code 调试配置（QEMU + GDB）
```

## 内存布局

### SBI 固件 (`sbi/sbi_base.ld`)
- **入口地址**: `0x80000000`
- **段顺序**: `.text.boot` → `.text` → `.rodata` → `.data` → `.bss`
- **BSS 段**: 通过 `bss_begin` / `bss_end` 符号标记

### 内核 (`kernel/linker.ld`)
- **入口地址**: `0x80200000`
- **段顺序**: 与 SBI 相同

## 构建方式

工具链文件已内嵌到根 `CMakeLists.txt` 中，直接执行：

```bash
# 配置并生成构建文件（默认 Debug 模式，含调试符号）
cmake -B build -S .

# 编译，生成 build/sbi/sbi.elf 和 build/kernel/kernel.elf
cmake --build build
```

**清理构建：**
```bash
rm -rf build && cmake -B build -S . && cmake --build build
```

## 运行与调试

### CMake 快捷目标

CMake 已内置 `run` 和 `debug` 目标：

**直接运行（QEMU 加载 SBI + Kernel）：**
```bash
cmake --build build --target run
```

**启动 QEMU 调试服务器（暂停等待 GDB 连接）：**
```bash
cmake --build build --target debug
```

### VS Code 调试

项目已配置两个调试目标：
- **`bios`**：调试 SBI 固件（`build/sbi/sbi.elf`）
- **`kernel`**：调试内核（`build/kernel/kernel.elf`）

### 手动运行

等价于上述 `run` / `debug` 目标的手动命令：

```bash
# run
qemu-system-riscv64 -nographic -machine virt -m 128M \
    -bios build/sbi/sbi.bin \
    -device loader,file=build/kernel/kernel.bin,addr=0x80200000

# debug
qemu-system-riscv64 -nographic -machine virt -m 128M \
    -bios build/sbi/sbi.bin \
    -device loader,file=build/kernel/kernel.bin,addr=0x80200000 \
    -s -S
```

**连接 GDB：**
```bash
gdb-multiarch build/kernel/kernel.elf
(gdb) set architecture riscv:rv64
(gdb) target remote localhost:1234
(gdb) break _start
(gdb) continue
```

QEMU 参数说明：
- `-s`：在 1234 端口启动 GDB 服务器（等价于 `-gdb tcp::1234`）
- `-S`：启动后暂停 CPU，等待 GDB 连接
- `-bios`：将二进制文件作为 BIOS/固件加载
- `-device loader,file=...,addr=...`：将文件加载到指定物理地址
- `-m 128M`：分配 128MB 内存
- `-nographic`：禁用图形界面，串口输出到终端

## 开发注意事项

1. **启动代码要求**：
   - `sbi/sbi_boot.s` 和 `kernel/boot.s` 均需要定义全局符号 `_start`
   - 需设置初始栈指针（SP，栈大小 4KB）
   - 目前代码中未清零 BSS 段，如需使用全局未初始化变量，需在启动代码中添加清零逻辑

2. **SBI → Kernel 切换流程**：
   - `sbi_main()` 配置 PMP（Physical Memory Protection），允许所有模式访问整个地址空间
   - 设置 `mstatus.MPP = PRV_S`（S 模式）
   - 设置 `mepc = 0x80200000`（内核入口）
   - 设置 `stvec = 0x80200000`（S 模式异常向量表）
   - 关闭 S 模式中断（`sie = 0`）和页表（`satp = 0`）
   - 执行 `mret` 进入 S 模式，跳转到内核

3. **高版本 QEMU 兼容性（重要）**：
   - Ubuntu 20.04 内置 QEMU 4.2.1 可直接运行，无需 PMP 配置
   - Ubuntu 22.04/24.04 等新版发行版内置 QEMU 6.2+/8.2+ **默认启用 PMP**，若 PMP 规则数为 0，`mret` 从 M 模式切换到 S 模式会触发指令访问异常
   - 解决方法：在 SBI 中初始化 PMP（`pmpaddr0` + `pmpcfg0`）

4. **架构约定**：
   - 64 位寄存器宽度（`riscv:rv64`）
   - ABI: `lp64`
   - 架构: `rv64imafd`
   - 编译模型: `medany`

4. **调试辅助**：VS Code 配置已启用汇编单步和混合源码/汇编显示（`set disassemble-next-line auto`）。
