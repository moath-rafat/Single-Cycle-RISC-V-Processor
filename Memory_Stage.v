module Memory_Stage(
    input clk, input[31:0] wData, input[31:0] addr, input rMem, input wMem, input MemOrReg,
    output reg[31:0] out, output reg[31:0] alu_out, output reg MemOrRegPass
);
    reg[7:0] DMEM[255:0];

    always @(posedge clk) begin
        if(wMem) begin
            DMEM[addr]     <= wData[7:0]; 
            DMEM[addr + 1] <= wData[15:8]; 
            DMEM[addr + 2] <= wData[23:16]; 
            DMEM[addr + 3] <= wData[31:24]; 
        end
    end    

    always @(*) begin
        if(rMem) out = {DMEM[addr + 3], DMEM[addr + 2], DMEM[addr + 1], DMEM[addr]};
        else     out = 32'b0;
        alu_out = addr;
        MemOrRegPass = MemOrReg;
    end
endmodule