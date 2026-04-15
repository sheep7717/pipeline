// Annotate this macro before synthesis
`define RUN_TRACE

// **************************** 与具体指令有关的宏定义 ****************************

`define OP_R 7'b0110011
`define OP_I 7'b0010011
`define OP_LW 7'b0000011
`define OP_JALR 7'b1100111
`define OP_S 7'b0100011 
`define OP_B 7'b1100011
`define OP_LUI 7'b0110111 
`define OP_J 7'b1101111 

`define F7_0 7'b0000000
`define F7_1 7'b0100000

`define F3_0 3'b000
`define F3_1 3'b001
`define F3_2 3'b010
`define F3_3 3'b011 
`define F3_4 3'b100 
`define F3_5 3'b101 
`define F3_6 3'b110 
`define F3_7 3'b111 

// ************************** 控制信号取值 ****************************************
`define NPC_PC4 2'b00
`define NPC_JAL 2'b01
`define NPC_BR 2'b10
`define NPC_JALR 2'b11
`define NPC_OP_WIDTH 1:0

`define WB_ALU 2'b00
`define WB_DRAM 2'b01
`define WB_PC4 2'b10
`define WB_EXT 2'b11 
`define RF_WSEL_WIDTH 1:0

`define EXT_I 3'b000
`define EXT_S 3'b001
`define EXT_B 3'b010
`define EXT_U 3'b011
`define EXT_J 3'b100 
`define EXT_SHIFT 3'b101
`define SEXT_OP_WIDTH 2:0

/*`define ALU_ADD 4'b0000
`define ALU_SUB 4'b0001 
`define ALU_AND 4'b0010 
`define ALU_OR 4'b0011
`define ALU_XOR 4'b0100 
`define ALU_SLL 4'b0101 
`define ALU_SRL 4'b0110 
`define ALU_SRA 4'b0111
`define ALU_BEQ 4'b1000
`define ALU_BLT 4'b1001
`define ALU_BGE 4'b1010


`define ALU_OP_WIDTH 3:0

`define ALUB_RS2 1'b0
`define ALUB_EXT 1'b1

`define OP_AUIPC  7'b0010111

`define ALUA_RS1  1'b0
`define ALUA_PC   1'b1

`define DMEM_LB   3'b000
`define DMEM_LH   3'b001
`define DMEM_LW   3'b010
`define DMEM_LBU  3'b011
`define DMEM_LHU  3'b100
`define DMEM_SB   3'b101
`define DMEM_SH   3'b110
`define DMEM_SW   3'b111*/
//up
`define ALU_ADD  4'b0000
`define ALU_SUB  4'b0001 
`define ALU_AND  4'b0010 
`define ALU_OR   4'b0011
`define ALU_XOR  4'b0100 
`define ALU_SLL  4'b0101 
`define ALU_SRL  4'b0110 
`define ALU_SRA  4'b0111
`define ALU_BEQ  4'b1000
`define ALU_BNE  4'b1001
`define ALU_BLT  4'b1010
`define ALU_BGE  4'b1011
`define ALU_SLT  4'b1100
`define ALU_SLTU 4'b1101
`define ALU_BLTU 4'b1110
`define ALU_BGEU 4'b1111

`define ALU_OP_WIDTH 3:0

`define ALUB_RS2 1'b0
`define ALUB_EXT 1'b1

`define OP_AUIPC 7'b0010111

`define ALUA_RS1 1'b0
`define ALUA_PC  1'b1

`define DMEM_OP_WIDTH 2:0//新增2.0

`define DMEM_LB  3'b000
`define DMEM_LH  3'b001
`define DMEM_LW  3'b010
`define DMEM_LBU 3'b011
`define DMEM_LHU 3'b100
`define DMEM_SB  3'b101
`define DMEM_SH  3'b110
`define DMEM_SW  3'b111
//down

// ************************** 与指令存储器 ROM 有关的宏定义 *************************

`define InstAddrBus 31:0 // ROM 的地址总线宽度
`define InstBus 31:0 // ROM 的数据总线宽度

// ************************** 与数据存储器 DATA_RAM 有关的宏定义 *************************

`define DataAddrBus 31:0 // 地址总线宽度
`define DataBus 31:0 // 数据总线宽度
`define ByteWidth 7:0 // 一个字节的宽度，8bit

// *********************** 与通用寄存器 Regfile 有关的宏定义 ***********************

`define RegAddrBus 4:0 // Regfile 模块的地址线宽度
`define RegBus 31:0 // Regfile 模块的数据线宽度
`define RegNum 32 // 通用寄存器的数量
`define RegNumLog2 5 // 寻址通用寄存器使用的地址位数

// ***************************** 流水线暂停 ************************************* 
`define StallBus 5:0


// 外设I/O接口电路的端口地址
`define PERI_ADDR_DIG   32'hFFFF_F000
`define PERI_ADDR_LED   32'hFFFF_F060
`define PERI_ADDR_SW    32'hFFFF_F070
`define PERI_ADDR_BTN   32'hFFFF_F078
