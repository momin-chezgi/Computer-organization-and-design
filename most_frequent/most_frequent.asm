main:
input_n:
	li a7, 5
	ecall
	mv s3, a0 # a3 denotes n
	li s4, 0 # s4 denotes most frequent number
	li s5, 1 # s5 is the frequency of the most frequent number
for :
	ble s3, zero, for_end
	give_input:
		li a7, 5
		ecall
		mv t0, a0
	addi s3, s3, -1
	bge s4, t0 end_swap
	mv s4, t0
	li s5, 1
	beq x0, x0, for
	end_swap:
	bne s4, t0, for
	addi s5, s5, 1
	beq x0, x0, for
for_end: 
print_out:
	li a7, 1
	mv a0, s4
	ecall
	li a7, 11
	li a0, 32
	ecall
	li a7, 1
	mv a0, s5
	ecall
exit:
	li a7, 10
	ecall