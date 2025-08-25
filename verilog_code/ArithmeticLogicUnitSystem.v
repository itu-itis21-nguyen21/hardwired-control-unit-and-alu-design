`timescale 1ns / 1ps

module ArithmeticLogicUnitSystem(
    input [2:0]RF_OutASel, 
    input [2:0]RF_OutBSel, 
    input [2:0]RF_FunSel, 
    input [3:0]RF_RegSel, 
    input [3:0]RF_ScrSel,
    
    input [4:0]ALU_FunSel,
    input      ALU_WF,
    
    input [1:0]ARF_OutCSel, //these inputs should be ARF_OutASel and ARF_OutBSel but they are written as ARF_OutCSel
    input [1:0]ARF_OutDSel, //and ARF_OutDSel at the testbench, thus we wrote them according to the testbench
    input [2:0]ARF_FunSel,
    input [2:0]ARF_RegSel,
    
    input      IR_LH,
    input      IR_Write,
    
    input      Mem_WR,
    input      Mem_CS,
    
    input [1:0]MuxASel,
    input [1:0]MuxBSel,
    input      MuxCSel,
    
    input      Clock, 
    output [15:0]IROut,
    output [3:0]ALUOutFlag
    );
    
    reg [15:0]MuxAOut;
    reg [15:0]MuxBOut;
    reg [7:0]MuxCOut;
    
    wire [15:0]ALUOut;
    //wire [3:0]ALUOutFlag; 
    
    wire [7:0]MemOut;
    
    //wire [15:0]IROut;
    
    wire [15:0]OutC;
    wire [15:0]Address;
    
    wire [15:0]OutA; 
    wire [15:0]OutB; 
    
    InstructionRegister IR(MemOut, IR_Write, IR_LH, Clock, IROut);
    AddressRegisterFile ARF(Clock, MuxBOut, ARF_OutCSel, ARF_OutDSel, ARF_RegSel, ARF_FunSel, OutC, Address);
    RegisterFile RF(MuxAOut, RF_OutASel, RF_OutBSel, RF_FunSel, RF_RegSel, RF_ScrSel, Clock, OutA, OutB);
    ArithmeticLogicUnit ALU(OutA, OutB, ALU_FunSel, ALU_WF, Clock, ALUOut, ALUOutFlag);
    Memory MEM(Address, MuxCOut, Mem_WR, Mem_CS, Clock, MemOut);
    
    always@(*) begin
        case(MuxASel)
            2'b00: MuxAOut <= ALUOut;
            2'b01: MuxAOut <= OutC;
            2'b10: MuxAOut <= MemOut;
            2'b11: MuxAOut <= IROut[7:0];
        endcase
        case(MuxBSel)
            2'b00: MuxBOut <= ALUOut;
            2'b01: MuxBOut <= OutC;
            2'b10: MuxBOut <= MemOut;
            2'b11: MuxBOut <= IROut[7:0];
        endcase
        case(MuxCSel)
            1'b0: MuxCOut <= ALUOut[7:0];
            1'b1: MuxCOut <= ALUOut[15:8];
        endcase        
    end

endmodule