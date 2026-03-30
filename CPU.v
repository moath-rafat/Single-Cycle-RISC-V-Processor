module CPU(input clk, input reset);

    // ================= FETCH =================
    wire [31:0] instruction;
    wire [31:0] PC;

    // ================= DECODE =================
    wire [31:0] rs1, rs2, imm;
    wire A_neg, B_neg, AluSrc;
    wire [2:0] alu_op;
    wire [31:0] PC_pass;
    wire beq_signal, bge_signal, bne_signal;
    wire rMem, wMem, MemOrReg;

    // ================= EXECUTE =================
    wire [31:0] alu_out;
    wire zero, bge, overflow;
    wire [31:0] PC_plus4, BranchAddr, StoreAddr;
    wire branch;
    wire wMemPass, rMemPass, MemOrRegPass;

    // ================= MEMORY =================
    wire [31:0] mem_out;
    wire [31:0] alu_out_mem;
    wire        MemOrRegPass_M;

    // ================= WRITE BACK =================
    wire [31:0] writeBackData;

    // ================= FETCH =================
    Fetch_Stage fetch(
        .reset(reset),
        .clk(clk),
        .PC_plus4(PC_plus4),
        .BranchAddr(BranchAddr),
        .branch(branch),
        
        .instruction(instruction),
        .PC(PC)
    );

    // ================= DECODE =================
    Decode_Stage decode(
        .reset(reset),
        .instruction(instruction),
        .clk(clk),
        .PC(PC),
        .wData(writeBackData),

        .rs1(rs1),
        .rs2(rs2),
        .imm(imm),
        .A_neg(A_neg),
        .B_neg(B_neg),
        .op(alu_op),
        .PC_pass(PC_pass),
        .AluSrc(AluSrc),
        .beq_signal(beq_signal),
        .bge_signal(bge_signal),
        .bne_signal(bne_signal),
        .rMem(rMem),
        .wMem(wMem),
        .MemOrReg(MemOrReg)
    );

    // ================= EXECUTE =================
    Execute_Stage execute(
        .A(rs1),
        .B(rs2),
        .imm(imm),
        .A_neg(A_neg),
        .B_neg(B_neg),
        .op(alu_op),
        .PC(PC_pass),
        .AluSrc(AluSrc),

        .beq_signal(beq_signal),
        .bge_signal(bge_signal),
        .bne_signal(bne_signal),
        .wMem(wMem),
        .rMem(rMem),
        .MemOrReg(MemOrReg),

        .out(alu_out),
        .zero(zero),
        .bge(bge),
        .overflow(overflow),
        .PC_plus4(PC_plus4),
        .BranchAddr(BranchAddr),
        .StoreAddr(StoreAddr),
        .branch(branch),
        .wMemPass(wMemPass),
        .rMemPass(rMemPass),
        .MemOrRegPass(MemOrRegPass)
    );

    // ================= MEMORY =================
    Memory_Stage mem(
        .clk(clk),
        .wData(rs2),
        .addr(alu_out),
        .rMem(rMemPass),
        .wMem(wMemPass),
        .MemOrReg(MemOrRegPass),

        .out(mem_out),
        .alu_out(alu_out_mem),
        .MemOrRegPass(MemOrRegPass_M)   
    );

    // ================= WRITE BACK =================
    WriteBack_Stage wr(
        .mem_out(mem_out),
        .alu_out(alu_out_mem),
        .MemOrReg(MemOrRegPass_M),
        
        .out(writeBackData)
    );
endmodule    