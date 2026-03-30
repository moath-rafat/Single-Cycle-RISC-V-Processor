module Execute_Stage (
    input[31:0] A, input[31:0] B, input[31:0] imm, input A_neg, input B_neg, input[2:0] op, input[31:0] PC, input AluSrc, 
    input beq_signal, input bge_signal, input bne_signal, input wMem, input rMem, input MemOrReg,
    output reg[31:0] out, output reg zero, output reg bge, output reg overflow, output reg[31:0] PC_plus4, 
    output reg[31:0] BranchAddr, output reg[31:0] StoreAddr, output reg branch, output reg wMemPass, output reg rMemPass, 
    output reg MemOrRegPass
); 
    reg [31:0]A_comp;
    reg [31:0]B_comp;
    reg [31:0]B_comp_plus;
    reg [31:0]B_comp_plus_plus;

    localparam 
    AND   = 3'b000,
    OR    = 3'b001,
    XOR   = 3'b010,
    STL  = 3'b011,
    SLL   = 3'b100,
    SRL   = 3'b101,
    SRA   = 3'b110,
    ADD   = 3'b111;
    
    always @(*) begin
        A_comp = A_neg ? ~A : A;
        B_comp = B_neg ? ~B : B;
        B_comp_plus = B_neg ? (B_comp + 1) : B_comp;
        B_comp_plus_plus = AluSrc ? imm : B_comp_plus;

        case(op)
            AND:        out = A_comp & B_comp_plus_plus;
            OR:         out = A_comp | B_comp_plus_plus;
            XOR:        out = A_comp ^ B_comp_plus_plus;
            STL:        out = ($signed(A_comp) < $signed(B_comp_plus_plus)) ? 32'b1 : 32'b0;
            SLL:        out = A_comp << B_comp_plus_plus[4:0];
            SRL:        out = A_comp >> B_comp_plus_plus[4:0];
            SRA:        out = $signed(A_comp) >>> B_comp_plus_plus[4:0];
            ADD:        out = A + B_comp_plus_plus; 
            default:    out = 32'b0;
        endcase    

        bge = ($signed(A) >= $signed(B)) ? 1'b1 : 1'b0;

        zero = (out == 32'b0) ? 1'b1 : 1'b0;

        overflow = (~A[31] & ~B_comp_plus[31] & out[31]) |  (A[31] &  B_comp_plus[31] & ~out[31]); 
    end

    always @(*) begin
        PC_plus4 = PC + 4;
        BranchAddr = PC + imm; 
        branch = (beq_signal && zero) | (bge_signal && bge) | (bne_signal && !zero);
        StoreAddr = B;

        wMemPass = wMem;
        rMemPass = rMem;
        MemOrRegPass = MemOrReg;
    end    
endmodule