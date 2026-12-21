main:
	li a7, 5
	ecall
	addi s0, a0, 0
	
	
	addi sp, sp, -400
	addi s1, sp, 0		#s1 = beginning of the array

	# t0 is the index
	li t0, 0
read_loop:
	bge t0, s0, read_done
	li a7, 5
	ecall
	slli t1, t0, 2
	add t2, s1, t1
	sw a0, 0(t2)
	addi t0, t0, 1
	beq x0, x0, read_loop

read_done:
	li s3, 0                # s3 = maxCount
	li s2, 0                # s2 = maxValue
	li s4, 0                # s4 = i

outer_loop:
	bge s4, s0, print_result

	#s7 = arr[i]
	slli t0, s4, 2
	add t0, s1, t0
	lw s7, 0(t0)

	li s6, 0                # s6 = count
	li s5, 0                # s5 = j

	inner_loop:
		bge s5, s0, inner_done

		slli t0, s5, 2
		add t0, s1, t0
		lw t1, 0(t0)

		bne t1, s7, skip_count
		addi s6, s6, 1

	skip_count:
		addi s5, s5, 1
		beq x0,x0 inner_loop

	inner_done:
		bge s3, s6, no_update
		addi s2, s7, 0
		addi s3, s6, 0

	no_update:
		addi s4, s4, 1
		beq x0, x0, outer_loop

print_result:
	li a7, 1
	addi a0, s2, 0
	ecall

	li a7, 11
	li a0, 32
	ecall

	li a7, 1
	addi a0, s3, 0
	ecall


	li a7, 11
	li a0, 32
	ecall

addi sp, sp, 400

li a7, 10
ecall