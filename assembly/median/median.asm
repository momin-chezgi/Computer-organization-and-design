main:
	addi sp, sp, -400
	mv s7, sp	# s7 = Beginning of the array
	
	
	li a7, 5
	ecall
	mv s4, a0            # s4 = remaining testcases

test_loop:
	beq s4, x0, end_main

	# the length of the array
	li a7, 5
	ecall
	mv s5, a0            # s5 = n

	# reading the elements of the array from s7
	mv t0, s7
	mv t1, s5

read_loop:
	beq t1, x0, read_done
	li a7, 5
	ecall
	sw a0, 0(t0)
	addi t0, t0, 4
	addi t1, t1, -1
	beq x0, x0, read_loop

read_done:

	mv a0, s7
	mv a1, s5
	jal x1, selection_sort

	srli s6, s5, 1
	slli t0, s6, 2
	add t0, s7, t0
	lw a0, 0(t0)          # a0 = median
	

	li a7, 1
	ecall

	li a0, 32
	li a7, 11
	ecall

	addi s4, s4, -1
	beq x0, x0, test_loop

end_main:
	addi sp, sp, 400
	li a7, 10
	ecall


selection_sort:
    # a0 = pointer to array
    # a1 = length
    slli t0, a1, 2
    add s2, a0, t0       # s2 = end pointer
    mv s0, a0            # s0 = current iterator

ss_for:
    bge s0, s2, ss_end_for

    mv s3, s0            # s3 = smallest index
    addi s1, s0, 4       # s1 = candidate iterator

ss_second_for:
    bge s1, s2, ss_end_second_for

    lw t3, 0(s3)         # *smallest
    lw t1, 0(s1)         # *candidate

    bge t1, t3, ss_end_if
    mv s3, s1            # smallest = candidate

ss_end_if:
    addi s1, s1, 4
    beq x0, x0, ss_second_for

ss_end_second_for:
    beq s0, s3, ss_end_second_if

    # swap
    mv t4, a0
    mv t5, a1

    mv a0, s0
    mv a1, s3

    lw t0, 0(a0)
    lw t1, 0(a1)
    sw t1, 0(a0)
    sw t0, 0(a1)

    mv a0, t4
    mv a1, t5

ss_end_second_if:
    addi s0, s0, 4
    beq x0, x0, ss_for

ss_end_for:
    jalr x0, x1, 0