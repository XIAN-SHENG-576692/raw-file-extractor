.syntax unified
.cpu cortex-m33
.thumb

.section .vectors, "a", %progbits
.word stack_top
.word reset_handler
.word default_handler  /* NMI */
.word default_handler  /* HardFault */
.word default_handler  /* MemManage */
.word default_handler  /* BusFault */
.word default_handler  /* UsageFault */
.word 0, 0, 0, 0
.word default_handler  /* SVCall */
.word default_handler  /* DebugMonitor */
.word 0
.word default_handler  /* PendSV */
.word default_handler  /* SysTick */
.rept 125              /* STM32U3C5 external IRQs 0 through 124. */
.word default_handler
.endr

.section .text.default_handler, "ax", %progbits
.thumb_func
default_handler:
    b default_handler

.section .note.GNU-stack, "", %progbits
