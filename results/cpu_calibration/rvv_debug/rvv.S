.section .text
.globl main
main:
  li t0, 0x600
  csrs mstatus, t0
  vsetivli t1, 4, e32, m1, ta, ma
  li t2, 4
  bne t1,t2,1f
  vmv.v.i v8, 7
  vadd.vi v9, v8, 4
  vmv.x.s a0, v9
  addi a0, a0, -11
  snez a0, a0
  ret
1:
  li a0,1
  ret
