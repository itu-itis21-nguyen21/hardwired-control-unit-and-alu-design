`timescale 1ns / 1ps

module AddressRegisterFile(
    input  Clock,
    input  [15:0] I,
    input  [1:0] OutCSel, 
    input  [1:0] OutDSel,
    input  [2:0] RegSel,
    input  [2:0] FunSel,
    output reg [15:0] OutC,
    output reg [15:0] OutD );
    
    wire [15:0] PCQ, ARQ, SPQ;
    Register PC(.I(I), .FunSel(FunSel), .E(~RegSel[2]), .Clock(Clock), .Q(PCQ));
    Register AR(.I(I), .FunSel(FunSel), .E(~RegSel[1]), .Clock(Clock), .Q(ARQ));
    Register SP(.I(I), .FunSel(FunSel), .E(~RegSel[0]), .Clock(Clock), .Q(SPQ));
    
    
    always@(*) begin
        case (OutCSel)
            2'b00: begin OutC <= PCQ;
                   end
            2'b01: begin OutC <= PCQ;
                   end
            2'b10: begin OutC <= ARQ;
                   end
            2'b11: begin OutC <= SPQ;
                   end
            endcase
            
         case (OutDSel)
            2'b00: begin OutD <= PCQ;
                   end
            2'b01: begin OutD <= PCQ;
                   end
            2'b10: begin OutD <= ARQ;
                   end
            2'b11: begin OutD <= SPQ;
                   end
            endcase
    end
endmodule