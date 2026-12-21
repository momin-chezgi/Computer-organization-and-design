
main:
	li a0, 5
	ecall
	mv s0, a0
	mv a1, a0
	li a2, a0
	slli a2, a2, 2
	
	mv s1, 
	input:  bge s1, sp, end_input
		
		beq x0, x0, input			
	end_input:
	mv a0, sp
	add a0, a0, a2
	jal x1 , selection_sort
	output:
	end_outptu:

beq x0, x0, end_selection_sort # It skips the selection_sort if didn't invoke
selection_sort:
	# a0 is the pointer to the first element in the array
	# a1 is the lenght of the array or n
	# s0 is the 'current' iterator 
	# s1 second iterator, 'candidate' to find the smallest number 
	# s2 is a constant iterator that shows the last element (after the array)
	mv t6, s0
	mv t5, s1
	mv t4, s2
	mv t3, s3
	
	slli t0, a1, 2
	add s2, a0, t0
	mv s0, a0
	for:
		bge s0, s2, end_for
		mv s3, s0 # s3 is 'smallest' variable
		addi s1, s0, 4
		
		second_for:
			bge  s1, s2, end_second_for
			lw t3, (s3) # *(smallest)
			lw t1, (s1) # *(candidate)
			if: ble t3, t1, end_if
				mv s3, s1
			end_if:	
			addi s1, s1, 4
			beq x0 ,x0, second_for
		end_second_for:
		second_if: beq s0, s3, end_second_if
			# n is not necessary for the remaining path
			# We just store the address of the first element that is into a0
			mv t4,a0
			mv t5, a1
			mv a0,s0
			mv a1, s3
			
			lw t0, (a0) 
			lw t1, (a1)
			sw t1, (a0)
			sw t0, (a1)
						
			mv a0, t4
			mv a1, t5
		end_second_if:
		addi s0, s0, 4
		beq x0, x0, for
	end_for:
	
	mv s0, t6
	mv s1, t5
	mv s2, t4
	mv s3, t3
	
	jalr x0, x1, 0
end_selection_sort: