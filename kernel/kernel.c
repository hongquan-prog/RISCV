#include "uart.h"
#include "init.h"

extern initcall_t __init_array_start[];
extern initcall_t __init_array_end[];

void module_init(void)
{
	for (initcall_t *p = __init_array_start; p < __init_array_end; p++)
	{
		(*p)();
	}
}

void kernel_main(void)
{
	uart_init();
	uart_send_string("Welcome RISC-V!\r\n");
	module_init();

	while (1)
	{
	}
}
