module Fetch_Stage(
    input clk, input[31:0] PC_plus4, input[31:0] BranchAddr, input branch, input reset,
    output reg[31:0] instruction, output reg[31:0] PC
);
    reg[7:0] IMEM[255:0];
    reg[31:0] PC_addr;

    initial begin
        $readmemh("prog.hex", IMEM);
    end

    always @(posedge clk) begin
        if(reset)
            PC_addr <= 0;
        else
            PC_addr <= branch ? BranchAddr : PC_plus4;
    end    

    always @(*) begin
        instruction = {IMEM[PC_addr + 3], IMEM[PC_addr + 2], IMEM[PC_addr + 1], IMEM[PC_addr]};
        PC = PC_addr;
    end    
endmodule