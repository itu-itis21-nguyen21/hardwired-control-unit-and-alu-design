`timescale 1ns / 1ps
module RegisterFile (
    input [15:0] I,
    input [2:0] OutASel,
    input [2:0] OutBSel,
    input [2:0] FunSel,
    input [3:0] RegSel,
    input [3:0] ScrSel,
    input Clock,
    output reg [15:0] OutA,
    output reg [15:0] OutB
    );
    wire [15:0] R1Q, R2Q, R3Q, R4Q, S1Q, S2Q, S3Q, S4Q;
    Register R1(.I(I), .FunSel(FunSel), .E(~RegSel[3]), .Clock(Clock), .Q(R1Q));
    Register R2(.I(I), .FunSel(FunSel), .E(~RegSel[2]), .Clock(Clock), .Q(R2Q));
    Register R3(.I(I), .FunSel(FunSel), .E(~RegSel[1]), .Clock(Clock), .Q(R3Q));
    Register R4(.I(I), .FunSel(FunSel), .E(~RegSel[0]), .Clock(Clock), .Q(R4Q));
    
    Register S1(.I(I), .FunSel(FunSel), .E(~ScrSel[3]), .Clock(Clock), .Q(S1Q));
    Register S2(.I(I), .FunSel(FunSel), .E(~ScrSel[2]), .Clock(Clock), .Q(S2Q));
    Register S3(.I(I), .FunSel(FunSel), .E(~ScrSel[1]), .Clock(Clock), .Q(S3Q));
    Register S4(.I(I), .FunSel(FunSel), .E(~ScrSel[0]), .Clock(Clock), .Q(S4Q));    
    always @(*) begin
        case(OutASel)
            3'b000: begin OutA <= R1Q; end
            3'b001: begin OutA <= R2Q; end
            3'b010: begin OutA <= R3Q; end
            3'b011: begin OutA <= R4Q; end
            3'b100: begin OutA <= S1Q; end
            3'b101: begin OutA <= S2Q; end
            3'b110: begin OutA <= S3Q; end
            3'b111: begin OutA <= S4Q; end
        endcase
        
        case(OutBSel)
            3'b000: begin OutB <= R1Q; end
            3'b001: begin OutB <= R2Q; end
            3'b010: begin OutB <= R3Q; end
            3'b011: begin OutB <= R4Q; end
            3'b100: begin OutB <= S1Q; end
            3'b101: begin OutB <= S2Q; end
            3'b110: begin OutB <= S3Q; end
            3'b111: begin OutB <= S4Q; end
        endcase
    end
endmodule