# QEMU 高版本 PMP 兼容性：mret 无法切换特权模式

## 现象

在 QEMU 6.2+ / 8.2+（如 Ubuntu 22.04/24.04 自带版本）中运行 BenOS，SBI 执行 `mret` 从 M 模式切换到 S 模式后：
- 串口无输出（不打印 "Welcome RISC-V!"）
- QEMU 陷入地址 `0x0` 的无限取指异常循环
- GDB 单步 `mret` 后 PC 变为 `0x0000000000000000`

在 QEMU 4.2.1（Ubuntu 20.04 自带版本）中无此问题。

## 根本原因

QEMU 高版本默认启用 **PMP（Physical Memory Protection）**。查看 QEMU 8.2.2 源码 `target/riscv/op_helper.c`：

```c
if (riscv_cpu_cfg(env)->pmp &&
    !pmp_get_num_rules(env) && (prev_priv != PRV_M)) {
    riscv_raise_exception(env, RISCV_EXCP_INST_ACCESS_FAULT, GETPC());
}
```

当满足以下三个条件时，`mret` 会直接抛出 **Instruction Access Fault**：
1. PMP 功能启用（高版本 QEMU 默认开启）
2. 当前没有配置任何 PMP 规则（`pmp_get_num_rules(env) == 0`）
3. `mret` 的目标特权模式 **不是 M 模式**（即 `mstatus.MPP != 3`）

异常发生后，CPU 的 EPC 指向 `mret` 指令本身，而 `tval = 0x0`，导致进入 `0x0` 地址的异常死循环。

## 修复方法

在 SBI 的 `sbi_main()` 中、执行 `mret` 之前，配置至少一条 PMP 规则，允许所有模式访问整个地址空间：

```c
/* 配置 PMP0：NAPOT 模式，覆盖整个地址空间，R/W/X 权限 */
asm volatile(
    "li t0, 0x3FFFFFFFFFFFFFFF\n"
    "csrw pmpaddr0, t0\n"
    "li t0, 0x1F\n"
    "csrw pmpcfg0, t0\n"
);
```

- `pmpaddr0 = 0x3FFFFFFFFFFFFFFF`：NAPOT 模式下表示从 0 开始的整个地址空间
- `pmpcfg0 = 0x1F`：NAPOT 模式（`A=11`），可读可写可执行（`R=1, W=1, X=1`）

## 参考

- 本书第 10 章对 PMP 有详细介绍及相关实验
- 作者说明：本书默认采用 Ubuntu 20.04 内置 QEMU 4.2.1，高版本 QEMU 需要额外初始化 PMP
