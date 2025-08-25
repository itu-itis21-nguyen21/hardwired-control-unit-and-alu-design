`timescale 1ns / 1ps
module ArithmeticLogicUnit(
    input  [15:0] A,
    input  [15:0] B,
    input  [4:0] FunSel,
    input  WF,
    input Clock,
    output reg [15:0] ALUOut,
    output reg [3:0] FlagsOut
 
    );
    // Zero|Carry|Negative|Overflow
    wire [7:0] temp_a; 
    wire [7:0] temp_b;
    reg [8:0] nine_temp;
    assign temp_a = A[7:0];
    assign temp_b = B[7:0];
    
    reg [16:0] temp_17bit ;
    wire [16:0] temp_A;
    assign temp_A = {1'b0, A};
    wire [16:0] temp_notB;
    assign temp_notB = {1'b0, ~B};
    
    reg C = 0;
    reg MSB;

always @(*) begin
        case (FunSel)
            5'b00000: 
            begin
                ALUOut[15:8] <= 8'b0;
                ALUOut[7:0] <= temp_a;
            end
            5'b00001:
            begin
                ALUOut[15:8] <= 8'b0;
                ALUOut[7:0] <= temp_b;
            end
            5'b00010: 
            begin
                ALUOut[15:8] <= 8'b0;
                ALUOut[7:0] <= ~temp_a;
            end
            5'b00011: 
            begin
                ALUOut[15:8] <= 8'b0;
                ALUOut[7:0] <= ~temp_b;
            end
            5'b00100:
            begin 
                nine_temp <= temp_a + temp_b;
                ALUOut <= nine_temp[7:0];
                ALUOut[15:8] <= 8'b0;
            end
            5'b00101: 
            begin
                nine_temp <= temp_a + temp_b + FlagsOut[2];
                ALUOut <= nine_temp[7:0];
                ALUOut[15:8] <= 8'b0;
            end
            5'b00110:
            begin 
                nine_temp <= temp_a + ~temp_b + 1;
                ALUOut <= nine_temp[7:0];
                ALUOut[15:8] <= 8'b0;
            end
            5'b00111:
            begin
                ALUOut[7:0] <= temp_a & temp_b;
                ALUOut[15:8] <= 8'b0;
            end
            5'b01000: 
            begin
                ALUOut[7:0] <= temp_a | temp_b;
                ALUOut[15:8] <= 8'b0;
            end
            5'b01001: 
            begin
                ALUOut[7:0] <= temp_a ^ temp_b;
                ALUOut[15:8] <= 8'b0;
            end
            5'b01001: 
            begin
                ALUOut[7:0] <= ~(temp_a & temp_b);
                ALUOut[15:8] <= 8'b0;
            end
            5'b01010:
            begin
                ALUOut[7:0] <= temp_a ^ temp_b;
                ALUOut[15:8] <= 8'b0;
            end
            5'b01011: 
            begin
                C <= temp_a[7];
                ALUOut[7:0] <= temp_a << 1; //lsl
                ALUOut[0] = 0;
                ALUOut[15:8] <= 8'b0;
            end
            5'b01100: 
            begin    
                C <= temp_a[0];
                ALUOut[7:0] <= temp_a >> 1; // lsr
                ALUOut[7] <= 0;
                ALUOut[15:8] <= 8'b0;
            end
            5'b01101: ///////
            begin
                MSB = temp_a[7];
                C <= temp_a[0];
                ALUOut[7:0] <= temp_a >>> 1; //asr A
                ALUOut[7] <= MSB;
                ALUOut[15:8] <= 8'b0;
            end
            5'b01110: 
            begin  // csl A
                ALUOut[7:0] <= {temp_a[6:0] ,FlagsOut[2]};
                C <= temp_a[7];
            end
            5'b01111: 
            begin  //csr A
                ALUOut[7:0] <= {FlagsOut[2], temp_a[7:1]};
                C <= temp_a[0]; 
                ALUOut[15:8] <= 8'b0;
            end
            5'b10000: 
            begin
                ALUOut = A;
            end  
             
            5'b10001: 
            begin
                ALUOut = B;
            end
    
            5'b10010: 
            begin
                ALUOut <= ~A;
            end
            
            5'b10011: 
            begin
                ALUOut <= ~B;
            end
            5'b10100: //addition//////////////////////////////////////
            begin
                temp_17bit = A + B;
    
                ALUOut = temp_17bit[15:0];
                // FLAG UPDATE
    
            end 
            
            5'b10101: //A + B + carry ///////////////////////////////
                begin 
                    temp_17bit = A + B;
                    temp_17bit = temp_17bit + FlagsOut[2]; 
                    ALUOut = temp_17bit[15:0];     
                end
                         
            5'b10110: //subtraction
                begin
                    temp_17bit <= A + ~B + 1;
                    ALUOut <= temp_17bit[15:0];  
                end
            
            5'b10111: 
            begin      
                ALUOut <= A & B;
            end
            5'b11000:
            begin 
                ALUOut <= A | B;     
            end
            5'b11001:  //xor
            begin 
                ALUOut <= A ^ B;     
            end
            5'b11010:  //nand
            begin 
                ALUOut <= ~(A & B);   
            end
            5'b11011:  //lsl
            begin
                C <= A[15];
                ALUOut[15:0] <= A << 1; 
                ALUOut[0] <= 0;
            end
            5'b11100: //lsr
            begin
                C <= A[0];
                ALUOut[15:0] <= A >> 1; // lsr
                ALUOut[15] <= 0;
            end
            5'b11101: //asr
                begin
                    MSB = A[15];
                    C <= A[0];
                    ALUOut[7:0] <= A >>> 1; //asr A
                    ALUOut[7] <= MSB;
                end
                
            5'b11110: //csl 
            begin 
                ALUOut[15:0] <= {A[14:0] ,FlagsOut[2]};
                C <= A[15];
            end
    
            5'b11111:  //csr
            begin  // 31f7 => 0011 0001 1111 0111 => 1001 1000 1111 1011 1 (98fb) =>act: 
                ALUOut[15:0] <= {FlagsOut[2], A[15:1]};
                C <= A[0];
            end
             
        endcase  
    end
    always @(posedge Clock) begin
        if(WF) begin
        case (FunSel)
            5'b00000: 
            begin
                if(ALUOut == 8'b0) FlagsOut[3] = 1;
                else FlagsOut[3] = 0;
                if(ALUOut[7] == 1) FlagsOut[1] = 1;
                else FlagsOut[1] = 1'b0;
            end
            5'b00001:
            begin
                if(ALUOut == 8'b0) FlagsOut[3] = 1; // z
                else FlagsOut[3] = 0;
                if(ALUOut[7] == 1) FlagsOut[1] = 1; // N
             else FlagsOut[1] = 1'b0;
            end
            5'b00010: 
            begin
                if(ALUOut == 8'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(ALUOut[7] == 1) FlagsOut[1] = 1; // N
                else FlagsOut[1] = 1'b0;
            end
            5'b00011: 
            begin
                if(ALUOut == 8'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(ALUOut[7] == 1) FlagsOut[1] = 1; // N
                else FlagsOut[1] = 0;
            end
            5'b00100:
            begin 
                if(ALUOut == 8'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(ALUOut[7] == 1) FlagsOut[1] = 1; // N
                else FlagsOut[1] = 0;
                if(nine_temp[8] == 1) FlagsOut[2] = 1; // C check
                else FlagsOut[2] = 0;
                if(temp_a[7] == temp_b[7] && temp_a[7] == ~ALUOut[7]) FlagsOut[0] = 1; // O
                else FlagsOut[0] = 0;
            end
            5'b00101: 
            begin
                if(ALUOut == 8'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(ALUOut[7] == 1) FlagsOut[1] = 1; // N
                else FlagsOut[1] = 0;
                if(nine_temp[8] == 1) FlagsOut[2] = 1; // C check
                else FlagsOut[2] = 0;
                if(temp_a[7] == temp_b[7] && temp_a[7] == ~ALUOut[7]) FlagsOut[0] = 1; // O
                else FlagsOut[0] = 0;
            end
            5'b00110:
            begin 
                if(ALUOut == 8'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(ALUOut[7] == 1) FlagsOut[1] = 1; // N
                else FlagsOut[1] = 0;
                if( A < B ) FlagsOut[2] = 1; // C check
                else FlagsOut[2] = 0;
                // pos - neg = neg, neg - pos = pos
                if(temp_a[7] == ~temp_b[7] && temp_b[7] == ALUOut[7]) FlagsOut[0] = 1; // O
                else FlagsOut[0] = 0;
            end
            5'b00111:
            begin
                if(ALUOut == 8'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(ALUOut[7] == 1) FlagsOut[1] = 1; // N
                else FlagsOut[1] = 0;
            end
            5'b01000: 
            begin
                if(ALUOut == 8'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(ALUOut[7] == 1) FlagsOut[1] = 1; // N
                else FlagsOut[1] = 0;
            end
            5'b01001: 
            begin
                if(ALUOut == 8'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(ALUOut[7] == 1) FlagsOut[1] = 1; // N
                else FlagsOut[1] = 0;
            end
            5'b01010:
            begin
                if(ALUOut == 8'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(ALUOut[7] == 1) FlagsOut[1] = 1; // N
                else FlagsOut[1] = 0;
            end
            5'b01011: 
            begin
                if(ALUOut == 8'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(ALUOut[7] == 1) FlagsOut[1] = 1; // N
                else FlagsOut[1] = 0;
                if(C == 1) FlagsOut[2] = 1;
                else FlagsOut[2] = 0;
            end
            5'b01100: 
            begin   
                if(ALUOut == 8'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(ALUOut[7] == 1) FlagsOut[1] = 1; // N
                else FlagsOut[1] = 0;
                if(C==1) FlagsOut[2] = 1;
                else FlagsOut[2] = 0;
            end
            5'b01101: 
            begin
                if(ALUOut == 8'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
            
                if(C == 1) FlagsOut[2] = 1; // C check
                else FlagsOut[2] = 1'b0;
            end
            
            5'b01110: 
            begin  // csl A
                if(ALUOut == 8'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(ALUOut[7] == 1) FlagsOut[1] = 1; // n check
                else FlagsOut[1] = 1'b0;
                if(C == 1) FlagsOut[2] = 1;
                else FlagsOut[2] = 0;
            end
            
            5'b01111: 
            begin 
                if(ALUOut == 8'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(ALUOut[7] == 1) FlagsOut[1] = 1; // n check
                else FlagsOut[1] = 1'b0;  
                if(C == 1) FlagsOut[2] = 1;
                else FlagsOut[2] = 0;
            end
            
            5'b10000: 
            begin
                // FLAG UPDATE
                if (ALUOut[15] == 1) FlagsOut[1] = 1; // negative
                else FlagsOut[1] = 0;
                if(ALUOut == 16'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
            end  
            
            5'b10001: 
            begin
                // FLAG UPDATE
                if (ALUOut[15] == 1) FlagsOut[1] = 1; // negative
                else FlagsOut[1] = 0;
                if(ALUOut == 16'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
            end
            
            5'b10010: 
            begin
                // FLAG UPDATE
                if (ALUOut[15] == 1) FlagsOut[1] = 1; // negative
                else FlagsOut[1] = 0;
                if(ALUOut == 16'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
            end
            
            5'b10011: 
            begin
                // FLAG UPDATE
                if (ALUOut[15] == 1) FlagsOut[1] = 1; // negative
                else FlagsOut[1] = 0;
                if(ALUOut == 16'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
            end
            
            5'b10100: 
            begin
                if (temp_17bit[15] == 1) FlagsOut[1] = 1; // negative
                else FlagsOut[1] = 0;
                if(temp_17bit == 16'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(A[15] == B[15] && A[15] == ~temp_17bit[15]) FlagsOut[0] = 1; // overflow
                else FlagsOut[0] = 0;
                if(temp_17bit[16] == 1) FlagsOut[2] = 1; // C check
                else FlagsOut[2] = 0;
            end
            
            5'b10101: 
            begin
                if (temp_17bit[15] == 1) FlagsOut[1] = 1; // negative
                else FlagsOut[1] = 0;
                if(temp_17bit[15:0] == 16'h0000) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(A[15] == B[15] && A[15] == ~temp_17bit[15]) FlagsOut[0] = 1; // overflow
                else FlagsOut[0] = 0;
                if(temp_17bit[16] == 1) FlagsOut[2] = 1; // C check
                else FlagsOut[2] = 0;
            end
            
            5'b10110: //subtraction
            begin
                if (ALUOut[15] == 1) FlagsOut[1] = 1; // negative
                else FlagsOut[1] = 0;
                if(ALUOut == 16'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                // pos - neg = neg, neg - pos = pos
                if(A[15] == ~B[15] && B[15] == ALUOut[15]) FlagsOut[0] = 1; // overflow
                else FlagsOut[0] = 0;
                if(A < B) FlagsOut[2] = 1; // C check
                else FlagsOut[2] = 0;   
            end
            
            5'b10111: 
            begin      
                if (ALUOut[15] == 1) FlagsOut[1] = 1; // negative
                else FlagsOut[1] = 0;
                if(ALUOut == 16'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
            end
            
            5'b11000:
            begin    
                if (ALUOut[15] == 1) FlagsOut[1] = 1; // negative
                else FlagsOut[1] = 0;
                if(ALUOut == 16'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
            end
            
            5'b11001:  //xor
            begin     
                if (ALUOut[15] == 1) FlagsOut[1] = 1; // negative
                else FlagsOut[1] = 0;
                if(ALUOut == 16'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
            end
            
            5'b11010:  //nand
            begin    
                if (ALUOut[15] == 1) FlagsOut[1] = 1; // negative
                else FlagsOut[1] = 0;
                if(ALUOut == 16'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
            end
            
            5'b11011:  //lsl
            begin
                FlagsOut[2] <= C;
                if (ALUOut[15] == 1) FlagsOut[1] = 1; // N
                else FlagsOut[1] = 0;
                if(ALUOut == 16'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(C == 1) FlagsOut[2] = 1;
                else FlagsOut[2] = 0;
            end
            
            5'b11100: //lsr
            begin
                if(ALUOut == 16'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(ALUOut[15] == 1) FlagsOut[1] = 1; // N
                else FlagsOut[1] = 0;
                if(C == 1) FlagsOut[2] = 1;
                else FlagsOut[2] = 0;
            end
            
            5'b11101: //asr
            begin
                if(ALUOut == 16'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                // Carry 
                if(C == 1) FlagsOut[2] <= 1;
                else FlagsOut[2] = 0;
            end
            
            5'b11110: //csl 
            begin
                if(ALUOut == 16'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(ALUOut[7] == 1) FlagsOut[1] = 1; // N
                else FlagsOut[1] = 0;
                if(C == 1) FlagsOut[2] = 1;
                else FlagsOut[2] = 0;
            end
            
            5'b11111:  //csr
            begin 
                if(ALUOut == 16'b0) FlagsOut[3] = 1; // Z
                else FlagsOut[3] = 0;
                if(ALUOut[15] == 1) FlagsOut[1] = 1; // N
                else FlagsOut[1] = 0;
                if(C==1) FlagsOut[2] <= 1;
                else FlagsOut[2] <= 0;
            end
        endcase
        end
    end
endmodule
