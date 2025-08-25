`timescale 1ns / 1ps

module InstructionRegister(
    input [7:0] I,
    input Write,
    input LH,
    input Clock,
    output reg [15:0] IROut
    );
    
    
    always@(posedge Clock) begin
        if(Write)begin
            if(LH) 
            begin
                IROut[15:8] <= I;
            end
            else 
            begin
                IROut[7:0] <= I;
            end
         end
         else begin
            IROut <= IROut;
         end    
    end
    
endmodule