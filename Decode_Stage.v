module Decode_Stage(
    input [31:0]instruction, input clk, input[31:0] PC, input[31:0] wData, input reset,
    output reg [31:0]rs1, output reg [31:0]rs2, output reg [31:0]imm, output reg A_neg, output reg B_neg, output reg[2:0] op, 
    output reg[31:0] PC_pass, output reg AluSrc, output reg beq_signal, output reg bge_signal, output reg bne_signal, 
    output reg rMem, output reg wMem, output reg MemOrReg
);        
    wire[4:0] rd = instruction[11:7];
    wire[6:0] opcode = instruction[6:0];
    wire[2:0] func3 = instruction[14:12];
    wire[6:0] func7 = instruction[31:25];

    reg       regWrite;  
    reg       regWritePass;
    reg[31:0] RegFile[31:0];

    localparam 
    R_typeOP  = 7'b0110011,
    I_typeOP  = 7'b0010011,
    LD_typeOP = 7'b0000011,
    SD_typeOP = 7'b0100011,
    B_typeOP  = 7'b1100011,
    AND   = 3'b000,
    OR    = 3'b001,
    XOR   = 3'b010,
    STL   = 3'b011,
    SLL   = 3'b100,
    SRL   = 3'b101,
    SRA   = 3'b110,
    ADD   = 3'b111;

    // Check RISC-V opcodes for reference     

    always @(*)  begin
        rs1 = RegFile[instruction[19:15]];
        rs2 = RegFile[instruction[24:20]];

        case(opcode)
            I_typeOP, LD_typeOP: imm = {{20{instruction[31]}}, instruction[31:20]};
            SD_typeOP: imm = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
            B_typeOP: imm = {{19{instruction[31]}}, instruction[31], instruction[7], instruction[30:25], instruction[11:8], 1'b0};
            default: imm = {{20{instruction[31]}}, instruction[31:20]};
        endcase
    end    

    always @(*) begin
        PC_pass = PC;
        case(opcode) 
            R_typeOP: begin
                regWrite = 1;
                MemOrReg = 1;
                AluSrc = 0;
                beq_signal = 0;
                bge_signal = 0;
                bne_signal = 0;
                rMem = 0;
                wMem = 0;
                A_neg = 0;

                if(func3 == 0 && func7 == 0) begin // ADD 
                    B_neg = 0;
                    op = ADD;    
                end 
                else if(func3 == 0 && func7 == 7'h20) begin // SUB
                    B_neg = 1;
                    op = ADD;
                end       
                else if(func3 == 3'h4 && func7 == 7'h0) begin // XOR
                    B_neg = 0;
                    op = XOR;
                end       
                else if(func3 == 3'h6 && func7 == 7'h0) begin // OR
                    B_neg = 0;
                    op = OR;
                end       
                else if(func3 == 3'h7 && func7 == 7'h0) begin // AND
                    B_neg = 0;
                    op = AND;
                end       
                else if(func3 == 3'h1 && func7 == 7'h0) begin // SLL
                    B_neg = 0;
                    op = SLL;
                end       
                else if(func3 == 3'h5 && func7 == 7'h0) begin // SRL
                    B_neg = 0;
                    op = SRL;
                end       
                else if(func3 == 3'h5 && func7 == 7'h20) begin // SRA
                    B_neg = 0;
                    op = SRA;
                end       
                else if(func3 == 3'h2 && func7 == 7'h0) begin // STL
                    B_neg = 0;
                    op = STL;
                end
                else begin
                    B_neg = 0;
                    op = 0;
                end           
            end

            I_typeOP: begin
                regWrite = 1;
                MemOrReg = 1;
                AluSrc = 1;
                beq_signal = 0;
                bge_signal = 0;
                bne_signal = 0;
                rMem = 0;
                wMem = 0;
                A_neg = 0;
                B_neg = 0;

                if(func3 == 0) begin // ADDI 
                    op = ADD;    
                end  
                else if(func3 == 3'h4) begin // XORI
                    op = XOR;
                end       
                else if(func3 == 3'h6) begin // ORI
                    op = OR;
                end       
                else if(func3 == 3'h7) begin // ANDI
                    op = AND;
                end       
                else if(func3 == 3'h1) begin // SLLI
                    op = SLL;
                end       
                else if(func3 == 3'h5) begin // SRLI
                    op = SRL;
                end       
                else if(func3 == 3'h5 && func7 == 7'h20) begin // SRAI
                    op = SRA;
                end       
                else if(func3 == 3'h2) begin // STLI
                    op = STL;
                end
                else begin
                    op = 0;
                end
            end  

            LD_typeOP: begin
                regWrite = 1;
                MemOrReg = 0;
                AluSrc = 1;
                beq_signal = 0;
                bge_signal = 0;
                bne_signal = 0;
                rMem = 1;
                wMem = 0;
                A_neg = 0;
                B_neg = 0;
                op = ADD;
            end          

            SD_typeOP: begin
                regWrite = 0;
                MemOrReg = 0;
                AluSrc = 1;
                beq_signal = 0;
                bge_signal = 0;
                bne_signal = 0;
                rMem = 0;
                wMem = 1;
                A_neg = 0;
                B_neg = 0;
                op = ADD;
            end

            B_typeOP: begin 
                regWrite = 0;
                MemOrReg = 0;
                AluSrc = 0;
                beq_signal = 0;
                bge_signal = 0;
                bne_signal = 0;
                rMem = 0;
                wMem = 0;
                A_neg = 0;
                B_neg = 1;
                op = ADD;
                beq_signal = 0;
                bge_signal = 0;
                bne_signal = 0;

                if(func3 == 0) begin
                    beq_signal = 1;
                end    
                else if(func3 == 1) begin
                    bne_signal = 1;
                end
                else if(func3 == 3'h5) begin
                    bge_signal = 1;
                end 
            end        
            default: begin
                regWrite = 0;
                MemOrReg = 0;
                AluSrc = 0;
                beq_signal = 0;
                bge_signal = 0;
                bne_signal = 0;
                rMem = 0;
                wMem = 0;
                A_neg = 0;
                B_neg = 0;
                op = ADD;
                beq_signal = 0;
                bge_signal = 0;
                bne_signal = 0;
            end    
        endcase
    end    

    integer i;

    always @(posedge clk) begin
        regWritePass = regWrite;
        
        if(reset) begin
            for(i = 0; i < 32; i = i + 1)
                RegFile[i] <= 0;
        end else begin
            if(regWritePass && rd != 0)
                RegFile[rd] <= wData;
        end
    end     
endmodule