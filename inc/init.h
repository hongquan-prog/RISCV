#ifndef _INIT_H
#define _INIT_H

typedef void (*initcall_t)(void);

#define __initcall(fn, level) \
    static initcall_t __initcall_##fn##_##level \
    __attribute__((used, section(".init.array." #level))) = fn

#define initcall0(fn) __initcall(fn, 0)
#define initcall1(fn) __initcall(fn, 1)
#define initcall2(fn) __initcall(fn, 2)
#define initcall3(fn) __initcall(fn, 3)
#define initcall4(fn) __initcall(fn, 4)
#define initcall5(fn) __initcall(fn, 5)
#define initcall6(fn) __initcall(fn, 6)
#define initcall7(fn) __initcall(fn, 7)
#define initcall8(fn) __initcall(fn, 8)
#define initcall9(fn) __initcall(fn, 9)

#endif
