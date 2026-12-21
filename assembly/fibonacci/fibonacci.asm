main:

    li a7, 5
    ecall

    jal ra, fib

    li a7, 1
    ecall

    li a0, 32
    li a7, 11
    ecall

exit:
    li a7, 10
    ecall


# fib(n)
# input : a0 = n
# output : a0 = fib(n)

fib:
    # if n < 1  => return 0
    li t0, 1
    blt a0, t0, fib_zero

    # if n == 1 => return 1
    beq a0, t0, fib_one_and_two

    # if n == 2 => return 1
    li t1, 2
    beq a0, t1, fib_one_and_two

    # n >= 3
    addi sp, sp, -12
    sw ra, 8(sp)
    sw a0, 4(sp)

    # fib(n - 1)
    addi a0, a0, -1
    jal ra, fib
    sw a0, 0(sp)

    # fib(n - 2)
    lw a0, 4(sp)
    addi a0, a0, -2
    jal ra, fib

    lw t0, 0(sp)
    add a0, a0, t0

    lw ra, 8(sp)
    addi sp, sp, 12
    jalr x0, 0(ra)

fib_zero:
    li a0, 0
    jalr x0, 0(ra)

fib_one_and_two:
    li a0, 1
    jalr x0, 0(ra)