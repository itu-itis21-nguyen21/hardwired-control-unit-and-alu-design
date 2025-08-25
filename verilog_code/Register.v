`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.03.2024 12:46:47
// Design Name: 
// Module Name: Register
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module Register(
    input [15:0] I,
    input [2:0] FunSel,
    input E,
    input Clock,
    output reg [15:0] Q
    );
    always@(posedge Clock) begin
        if(E) begin
            case(FunSel)
                3'b000: Q <= Q-1;
                3'b001: Q <= Q+1;
                3'b010: Q <= I;
                3'b011: Q <= 16'b0;
                3'b100: begin
                            Q[15:8] <= 8'b0; // Clear Q(15-8)
                            Q[7:0] <= I[7:0]; // Write low byte of I to Q(7-0)
                        end
                3'b101: Q[7:0] <= I[7:0];
                3'b110: Q[15:8] <= I[7:0];
                3'b111: begin
                                Q[15:8] <= {8{I[7]}};
                                Q[7:0] <= I[7:0];
                        end
                 default: Q <= Q;
            endcase
        end
    end
endmodule
