// Minimal bare-metal environment for riscv-tests on a core without CSRs.
// Replaces riscv-tests' env/p/riscv_test.h (which needs Zicsr and traps).
// Once Zicsr + traps land, switch to the stock "p" environment.
#ifndef _ENV_BARE_RV32_H
#define _ENV_BARE_RV32_H

#define RVTEST_RV32U .macro init; .endm
#define RVTEST_RV64U RVTEST_RV32U
#define TESTNUM gp

#define RVTEST_CODE_BEGIN        \
        .section .text.init;     \
        .align  6;               \
        .globl _start;           \
_start:                          \
        li gp, 0;                \
        init;

#define RVTEST_CODE_END          \
        unimp

#define RVTEST_PASS              \
        fence;                   \
        li a0, 1;                \
        la t0, tohost;           \
        sw a0, 0(t0);            \
1:      j 1b;

#define RVTEST_FAIL              \
        fence;                   \
        slli a0, TESTNUM, 1;     \
        ori a0, a0, 1;           \
        la t0, tohost;           \
        sw a0, 0(t0);            \
1:      j 1b;

#define EXTRA_DATA

#define RVTEST_DATA_BEGIN                                       \
        EXTRA_DATA                                              \
        .pushsection .tohost,"aw",@progbits;                    \
        .align 6; .global tohost; tohost: .dword 0; .size tohost, 8; \
        .align 6; .global fromhost; fromhost: .dword 0; .size fromhost, 8; \
        .popsection;                                            \
        .align 4; .global begin_signature; begin_signature:

#define RVTEST_DATA_END .align 4; .global end_signature; end_signature:

#endif
