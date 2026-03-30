module WriteBack_Stage( 
    input[31:0] mem_out, input[31:0] alu_out, input MemOrReg,
    output reg[31:0] out
);

    always @(*) begin
        out = (MemOrReg ? alu_out : mem_out);
    end
endmodule