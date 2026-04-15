.text

.macro push %a
	addi sp, sp, -4
	sw %a, 0(sp) 
.end_macro

.macro pop %a
	lw   %a, 0(sp) 
	addi sp, sp, 4
.end_macro

.macro print %reg, %mode
	push  a0
	push  a7
    ori   a0, %reg, 0
    ori   a7, zero, %mode
    ecall
    pop   a7
    pop   a0
.end_macro

RUN:

TEST:
	# add 11.5 + 2.7 = 14.2
	# lui s3, 0x0020b
	# addi s3, s3, 0x527
	
	# sub 11.5 - 2.7 = 8.8
	# lui s3, 0x0040b
	# addi s3, s3, 0x527
	
	# mul 11.4 * 16= 182.4
	# lui s3, 0x0060b
	# addi s3, s3, 0x404
	
	# div 11.5 / 8= 1.4375
	# div 11.4 / 2 = 5.7
	# lui s3, 0x0080b
	# addi s3, s3, 0x503
	
	# LFSR 11.5 8
	# lui s3, 0x00a0b
	# addi s3, s3, 0x503
	

INITIAL:
	lui s0, 0xFFFFF # 数码管地址
	addi s1, s0, 0x60 # LED 地址
	addi s2, s0, 0x70 # 拨码开关地址
	
TEST_LED:	# 测试 LED
	lw s3, 0(s2) # 读 拨码开关
	sw s3, 0(s1) # 写 LED
	
SPLIT: 		# 分割开关SW
	andi s5, s3, 0xFF # numB:SW[7:0]
	srli s3, s3, 8
	andi s4, s3, 0xFF # numA: SW[15:0]
	srli, s3, s3, 8
	andi s6, s3, 0xE0 
	srli s6, s6, 5 # op: SW[23:21]
	
PREPROCESSING:	# 数据预处理
	andi s7, s4, 0xF0	# numA 整数部分
	srli s7, s7, 4
	andi s8, s4, 0xF	# numA 小数部分
	andi s9, s5, 0xF0	# numB 整数部分
	srli s9, s9, 4
	andi s10, s5, 0xF	# numB 小数部分
	
MAIN:
	addi a0, zero, 0
	addi a1, zero, 1
	addi a2, zero, 2
	addi a3, zero, 3
	addi a4, zero, 4
	addi a5, zero, 5

	addi x16, zero, 10 # 比较位
	
	beq s6, a0, RESET
	beq s6, a1, ADD
	beq s6, a2, SUB
	beq s6, a3, MUL
	beq s6, a4, DIV
	beq s6, a5, LFSR

	# t0 保存小数部分结果
	# t1 保存整数部分结果
	
ADD:
	add t0, s8, s10 	# 小数部分相加
	add t1, s7, s9		# 整数部分相加
	blt t0, x16, EXIT_ADD
	addi t0, t0, -10
	addi t1, t1, 1
	
	EXIT_ADD:
		j CONVERT
		
SUB:
	bgt s7, s9, START_SUB
	bne s7, s9, SWAP
	bge s8, s10, START_SUB
	bne s8, s10, SWAP
	
	SWAP:
		# 交换整数
		add t0, s7, zero
		add s7, s9, zero
		add s9, t0, zero
		
		# 交换小数
		add t0, s8, zero
		add s8, s10,  zero
		add s10, t0, zero

	START_SUB:
		bge s8, s10 CONTINUE_SUB
		addi, s7, s7, -1
		addi s8, s8, 10
		
	CONTINUE_SUB:
		sub t0, s8, s10
		sub t1, s7, s9
		j CONVERT
		
MUL:
	jal ra MERGE_B
	
	MUL_LOOP:
		ble s9, zero, EXIT_MUL
		slli, t1, t1, 1
		slli, t0, t0, 1

		blt t0, x16, CONTINUE_MUL
		addi t0, t0, -10
		addi t1, t1, 1
		
	CONTINUE_MUL:
		addi, s9, s9, -1
		j MUL_LOOP
		
	EXIT_MUL:
		j CONVERT
	
DIV:
	jal ra MERGE_B
	
	DIV_LOOP:
		ble s9, zero, EXIT_DIV
		andi t2, t1, 1 # 判奇偶
		beq t2, zero, CONTINUE_DIV
		# 算位数
		addi t3, t0, 0
		jal ra DIV_CONVERT
		addi, t0, t3, 0
	
	CONTINUE_DIV:
		andi t4, t0, 1
		beq t4, zero, NOT_MUL_TEN
		slli, t2, t0, 3
		slli, t0, t0, 1
		add t0, t0, t2
	NOT_MUL_TEN:
		srli t1, t1, 1
		srli t0, t0, 1
		addi, s9, s9, -1
		j DIV_LOOP
		
	EXIT_DIV:
		j CONVERT
		
DIV_CONVERT:
	addi a0, zero, 0
	addi a1, zero, 1000
	addi a2, zero, 100
	addi a3, zero, 10
	
	bge t3, a1, DIV_THOUSAND
	bge t3, a2, DIV_HUNDRED
	bge t3, a3, DIV_TEN
	
	addi t3, t3, 10
	j EXIT_CONVERT
	
	DIV_THOUSAND:
		addi, t3, t3, 2000
		addi, t3, t3, 2000
		addi, t3, t3, 2000
		addi, t3, t3, 2000
		addi, t3, t3, 2000
		j EXIT_CONVERT
		
	DIV_HUNDRED:
		addi, t3, t3, 1000
		j EXIT_CONVERT
		
	DIV_TEN:
		addi, t3, t3, 100
		j EXIT_CONVERT
			
	EXIT_CONVERT:
		jr ra


MERGE_B:
	# B 视为整数
	slli, s9, s9, 16
	add, s9, s9, s10
	
	addi t0, s8, 0
	addi t1, s7, 0	
	jr ra

LFSR:
	SEED:
		add t3, zero, s4	# A
		slli t3, t3, 8
		add t3, t3, s5	# B
		slli t3, t3, 8
		add t3, t3, s4
		slli t3, t3, 8
		add t3, t3, s5
		addi s6, zero, 5
		
		sw t3, 0(s0)
		
	GEN:
		addi t4, t3, 0
		andi t5, t4, 0x01
		addi t6, t5, 0
		srli t4, t4, 1
		andi t5, t4, 0x01
		xor t6, t6, t5
		srli t4, t4, 20
		andi t5, t4, 0x01
		xor t6, t6, t5
		srli t4, t4, 10
		andi t5, t4, 0x01
		xor t6, t6, t5
		
	 	slli t3, t3, 1
	 	add t3, t3, t6
	 	
	 	addi s11, t3, 0
	 	
	 	li t4, 10000000
	 DELAY:
	 	beq t4, zero, SHOW
	 	addi t4, t4, -1
	 	j DELAY

		
RESET:
	addi t0, zero, 0
	addi t1, zero, 0
	j CONVERT

CONVERT:  	# 转十进制
	
	# 整数转十进制
	addi t3, t1, 0
	jal ra SUB_CONVERT
	addi,t1, t3, 0
	
	
	# 小数转十进制
	addi t3, t0, 0
	jal ra SUB_CONVERT
	addi, t0, t3, 0
	
	add s11, zero, t0
	slli, t1, t1, 16
	add s11, s11, t1
	
	j SHOW
		
SUB_CONVERT:
	addi a0, zero, 0
	addi a6, zero, 1000
	addi a7, zero, 0
	THOUSAND:
		blt t3, a6, HUNDRED
		sub, t3, t3, a6
		addi a7, a7, 1
		j THOUSAND
	
	HUNDRED:
		slli, a7, a7, 12
		add, a0, a0, a7
		addi a6, zero, 100
		addi a7, zero, 0
		HUNDRED_LOOP:
			blt t3, a6, TEN
			sub, t3, t3, a6
			addi a7, a7, 1
			j HUNDRED_LOOP
			
	TEN:
		slli, a7, a7, 8
		add, a0, a0, a7
		addi a6, zero, 10
		addi a7, zero, 0
		TEN_LOOP:
			blt t3, a6, ONE
			sub, t3, t3, a6
			addi a7, a7, 1
			j TEN_LOOP
			
	ONE:
		slli a7, a7, 4
		add a0, a0, a7
		add a0, a0, t3
		
		addi t3, a0, 0
		jr ra
					
SHOW:
	sw s11, 0(s0)	# 显示结果
	
	lw s3, 0(s2)
	srli s3, s3, 21
	beq s3, a5, RANDOM
	j RUN
	
RANDOM:
	bne s6, a5 LFSR
	j GEN

EXIT:
	ori a7, zero, 10
	ecall
	


	
	
	
	

	
	
	

	

	

	

	
	
	
	
