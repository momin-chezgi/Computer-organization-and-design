main:
li a7, 5
ecall
mv s3, a0 # a3 = n which denotes the number of test cases
li s4, 0 #s4 is the iterator that goes from 0 to n-1
addi s5, sp, -4 #s5 is a pointer to the bottom of the stack
for: 
	bge s4, s3, for_end
	give_input:
		li a7, 5
		ecall
		mv s0, a0
		ecall
		mv s1, a0
		ecall
		mv s2, a0

	calculate_the_sums_of_the_couples:
		add a0, zero, s0
		add a1, zero, s1
		add a2, zero, s2
		add t0, a0, a1
		add t1, a1, a2
		add t2, a2, a0

	check_the_triangle_inequality:
		bgeu a2, t0, else
		bgeu a0, t1, else
		bgeu a1, t2, else
		li a3, 1
		beq zero, zero, store_the_output
	else:
		addi a3, zero, 0
	store_the_output:
		addi sp, sp, -4
		sw a3, 0(sp)
	addi s4, s4, 1
	beq zero, zero, for 
for_end:

print_out:
	second_for:
		blt s5, sp, second_for_end
		li a7, 1
		lw a0, 0(s5)
		ecall
		addi s5, s5, -4
		li a7, 11
		li a0, 32
		ecall
		beq zero, zero, second_for
	second_for_end:
end:
li a7, 10
ecall
