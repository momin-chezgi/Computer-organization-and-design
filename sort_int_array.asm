
test_selectino_sort:
	li a1, 5
	addi sp, sp, -20
	li t0, 7
	sw t0, (sp)
	li t0, 2
	sw t0, 4(sp)
	li t0, 10
	sw t0, 8(sp)
	li t0, 1
	sw t0, 12(sp)
	li t0, 10
	sw t0, 16(sp)
	mv a0, sp
	
	jal x1, selection_sort

	li a7, 1
	lw a0, (sp)
	ecall
	lw a0, 4(sp)
	ecall
	lw a0, 8(sp)
	ecall
	lw a0, 12(sp)
	ecall
	lw a0, 16(sp)
	ecall 

beq x0, x0, end_selection_sort # It skips the selection_sort if didn't invoke
selection_sort:
	# a0 is the pointer to the first element in the array
	# a1 is the lenght of the array or n
	li s0, 0 # the 'current' iterator is s0
	li s1, 0 # s1 second iterator, 'candidate' to find the smallest number 
	# s2 is a constant iterator that shows the last element (after the array)
	add s2, a0, a1
	for:
		bge a0, s2, end_for
		mv s3, s0 # s3 is 'smallest' variable
		second_for:
			bge  s1, s2, end_second_for
			lw t3, (s3) # *(smallest)
			lw t1, (s1) # *(candidate)
			if: ble t3, t1, end_if
				mv s3, s1
			end_if:	
			beq x0 ,x0, second_for
		end_second_for:
		second_if: beq s0, s3, end_second_if
			# n is not necessary for the remaining path
			# We just store the address of the first element that is into a0
			mv s4,a0
			mv a0,s0
			mv a1, s3
			jal x1, swap
		end_second_if:
		addi s0, s0, 1
		beq x0, x0, for
	end_for:
	

	swap:
		# given arguments are addresses a0 and a1
		lw t0, (a0) 
		lw t1, (a1)
		sw t1, (a0)
		sw t0, (a1)
		jalr x0, 0(x1)
	end_swap:
	jalr x0, x1, 0
end_selection_sort: