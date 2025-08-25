    `timescale 1ns / 1ps
    module CPUSystem(
        input Clock,
        input Reset,
        output wire [7:0] T
    );
        wire [15:0]IROut;
        wire [2:0]RF_OutASel, RF_OutBSel, RF_FunSel;
        wire [3:0]RF_RegSel, RF_ScrSel, ALUOutFlag;
        wire [4:0]ALU_FunSel;
        wire ALU_WF;
        wire[1:0] ARF_OutCSel, ARF_OutDSel;
        wire[2:0] ARF_FunSel, ARF_RegSel;
        wire IR_LH, IR_Write;
        wire Mem_WR, Mem_CS;
        wire[1:0] MuxASel, MuxBSel;
        wire MuxCSel;

        ArithmeticLogicUnitSystem _ALUSystem(
            .RF_OutASel(RF_OutASel), 
            .RF_OutBSel(RF_OutBSel), 
            .RF_FunSel(RF_FunSel),
            .RF_RegSel(RF_RegSel),
            .RF_ScrSel(RF_ScrSel),
            .ALU_FunSel(ALU_FunSel),
            .ALU_WF(ALU_WF),
            .ARF_OutCSel(ARF_OutCSel), 
            .ARF_OutDSel(ARF_OutDSel), 
            .ARF_FunSel(ARF_FunSel),
            .ARF_RegSel(ARF_RegSel),
            .IR_LH(IR_LH),
            .IR_Write(IR_Write),
            .Mem_WR(Mem_WR),
            .Mem_CS(Mem_CS),
            .MuxASel(MuxASel),
            .MuxBSel(MuxBSel),
            .MuxCSel(MuxCSel),
            .Clock(Clock),
            .IROut(IROut),
            .ALUOutFlag(ALUOutFlag)
            );
            task ClearRegisters;
                begin
                    _ALUSystem.RF.R1.Q = 16'd0;
                    _ALUSystem.RF.R2.Q = 16'd0;
                    _ALUSystem.RF.R3.Q = 16'h0;
                    _ALUSystem.RF.R4.Q = 16'h0;
                    _ALUSystem.RF.S1.Q = 16'h0;
                    _ALUSystem.RF.S2.Q = 16'h0;
                    _ALUSystem.RF.S3.Q = 16'h0;
                    _ALUSystem.RF.S4.Q = 16'h0;
                    _ALUSystem.ARF.PC.Q = 16'h0;
                    _ALUSystem.ARF.AR.Q = 16'd22;
                    _ALUSystem.ARF.SP.Q = 16'd10;
                    
                end
            endtask
            initial begin
                ClearRegisters();
            end
        ControlUnit _ControlUnit(
            Clock, IROut, ALUOutFlag, Reset,RF_OutASel, RF_OutBSel, RF_FunSel, RF_RegSel,RF_ScrSel, ALU_FunSel, ARF_OutCSel, 
            ARF_OutDSel, ARF_FunSel, ARF_RegSel, IR_LH, IR_Write, Mem_WR, Mem_CS, MuxASel, MuxBSel, MuxCSel, T, ALU_WF
        );

    endmodule

    module ControlUnit(
        input Clock,
        input [15:0] IROut,
        input [3:0] ALUOutFlag,
        input Reset,

        output [2:0] RF_OutASel, RF_OutBSel, RF_FunSel,
        output [3:0] RF_RegSel, RF_ScrSel,
        output reg [4:0] ALU_FunSel,
        output [1:0] ARF_OutCSel, ARF_OutDSel,
        output [2:0] ARF_FunSel, ARF_RegSel, 
        output IR_LH, IR_Write,
        output Mem_WR, Mem_CS,
        output [1:0] MuxASel, MuxBSel,
        output MuxCSel,
        output reg[7:0]T,
        output ALU_WF
        );


        reg [3:0] SC;
        reg [33:0] D; //33 operations
        reg S, TYP_SRC1, TYP_SRC2, TYP_DST;
        reg [3:0] DEC_DEST, DEC_RSel;
        reg [1:0]RSel;
        wire SC_Reset;
        //wire []RF_ScrSel

        always @ (posedge Clock) begin
            if (SC_Reset | SC === 4'bx)
                SC <= 4'd0;
            else begin
                SC <= SC + 1;
            end
        end    
        always @ (SC) begin
            T = 16'd0;
            T[SC] = 1;
        end

        always @ (posedge T[2]) begin //decode
            #0.1;
            D = 34'd0;
            D[IROut[15:10]] = 1;
            DEC_DEST = 4'b1111;
            DEC_DEST[2'b11 - IROut[7:6]] = 0;
            S = IROut[9];
            RSel = IROut[9:8];
            DEC_RSel = 4'b1111;
            DEC_RSel[2'b11 - RSel] = 0;
            TYP_SRC1 = IROut[5]; // 0 for arf, 1 for rf
            TYP_SRC2 = IROut[2];
            TYP_DST = IROut[8];
            if(~TYP_DST) begin
                DEC_DEST = 4'b1111;
                case(IROut[7:6])
                    2'b00: DEC_DEST[2] = 0;
                    2'b01: DEC_DEST[2] = 0;
                    2'b10: DEC_DEST[0] = 0;
                    2'b11: DEC_DEST[1] = 0;
                endcase
            end

            // $display("DECODER D: %d", D[17]);
        end

        assign IR_LH = T[1];
        assign IR_Write = (T[0] | T[1]);
        
        assign MuxASel = (T[2] & D[0]) ? 2'b11 : ( (T[3] & D[0]) | (T[2] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & ~(TYP_SRC1 & TYP_SRC2)) | (T[3] & (D[12] | D[13] | D[16] | D[15] | D[21]|D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & ~TYP_SRC1 & ~TYP_SRC2) | (T[2] & D[30]) ? 2'b01 : 
                        (T[2] & (D[5] | D[6] | D[24]) & TYP_SRC1) | (T[2] & (D[12] | D[13] | D[16] | D[15] | D[21]|D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & TYP_SRC1 & TYP_SRC2) | (T[3] & (D[14] | ((D[21]|D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & (TYP_SRC1 ^ TYP_SRC2) ))) | (T[4] & (D[21]|D[12] | D[13] | D[16] | D[15] | D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & TYP_DST) ? 2'b00 : 
                        (T[2] & (D[17] | D[20]) ? 2'b11 : ((T[2] & (D[5] | D[6] | D[24]) & ~TYP_SRC1 & TYP_DST) | (T[2] & D[14] & ~TYP_SRC1) ? 2'b01 : ((T[2] | T[3]) & (D[3] | D[18] | D[32]) ? 2'b10 : (T[2] & (D[7] | D[8] | D[9] | D[10] | D[11]) & TYP_SRC1 & TYP_DST? 2'b00 : 2'b00))))); //second part will change
        
        assign MuxBSel = ((T[4] & D[0]) | (T[2] & (D[7] | D[8] | D[9] | D[10] | D[11] | D[5] |D[6] | D[24]) & ~TYP_DST & TYP_SRC1) | (T[3] & D[14]) | (T[2] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & TYP_SRC1 & TYP_SRC2) | (T[3] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & TYP_SRC1 & ~TYP_SRC2 & ~TYP_DST) |(T[4] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29])) | (T[5] & D[30]) ? 2'b00 : ((T[3] & D[0]) | T[2] & (D[7] | D[8] | D[9] | D[10] | D[11]) & ~TYP_DST & ~TYP_SRC1 ? 2'b01 : (T[2] & (D[5] | D[6] | D[24]) & ~TYP_DST & ~TYP_SRC1 ? 2'b01 
                        : (T[2] & D[31]) ? (2'b10) : 2'b00 )));
        assign MuxCSel = (T[2] & (D[4] | D[19] | D[33])) | (T[4] & D[30]);

        assign RF_RegSel = ((T[2] | T[3]) & (D[5] | D[6] | D[24]) & TYP_DST) | (T[2] & (D[12] | D[13] | D[16] | D[15] | ((D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & TYP_SRC1 & TYP_SRC2 & TYP_DST))) | (T[2] & (D[7] | D[8] | D[9] | D[10] | D[11]) & TYP_DST) | (T[3] & D[14] & TYP_DST) | (T[3] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & (TYP_SRC1 ^ TYP_SRC2) & TYP_DST) | (T[4] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & TYP_DST) ? DEC_DEST : (T[2] & (D[17] | D[20])) | ((T[2] | T[3]) & (D[3] | D[18]  | D[32])) ? DEC_RSel : 4'b1111;
        assign RF_ScrSel = (T[2] & (D[0] | D[30])) ? 4'b0111: (T[3] & D[0]) ? 4'b1011 :  (T[2] & D[14] & ~TYP_SRC1) | (T[2] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & ~(TYP_SRC1 & TYP_SRC2)) ? 4'b0111 : (T[3] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & ~TYP_SRC1 & ~TYP_SRC2) ? 4'b1011 : 4'b1111;
        
        assign RF_FunSel = ((T[2] & (D[0] | D[12] | D[13] | D[16] | D[15] | D[21] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) ) | (T[2] & (D[5] | D[6] | D[24])) | (T[3] & (D[0] | D[14] | ((D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & TYP_DST & ~(TYP_SRC1 & TYP_SRC2)))) | (T[2] & (D[7] | D[8] | D[9] | D[10] | D[11] | D[14]) & TYP_DST) | (T[4] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29])) | (T[3] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & ~TYP_SRC1 & ~TYP_SRC2) | (T[2] & D[30]) ? 3'b010 : ((T[3] & D[5]) ? 3'b001 :   (T[3] & D[6] ? 3'b000 :  ((T[2] & D[17]) | (T[3] & (D[3] | D[18]  | D[32])) ? 3'b110 : (T[2] & (D[20] | D[3] | D[18]  | D[32]) ? 3'b101 : 3'b011)))));
        assign RF_OutASel = ((T[3] | T[4]) & D[0]) | ((T[3] | T[4]) & D[30]) ? 3'b100 :
                        ((TYP_SRC1 & T[2] & (D[5] | D[6] | D[24])) | (T[2] & (D[12] | D[13] | D[16] | D[15] | D[21] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & TYP_SRC1)) ? 
                        {1'b0, IROut[4], IROut[3]} :
                        ( (T[2] |T[3]) & (D[4] | D[19] | D[33])) | (T[5] & D[30]) ? {1'b0, RSel[1], RSel[0]} : 
                        ( T[2] & (D[7] | D[8] | D[9] | D[10] | D[11]) & TYP_SRC1) | (T[3] & D[14] & TYP_SRC1) ? {1'b0, IROut[4], IROut[3]} :
                        (T[3] & D[14] & ~TYP_SRC1) ? (3'b100) : 
                        (T[3] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & (TYP_SRC1 & ~TYP_SRC2)) ? {1'b0, IROut[4], IROut[3]} :
                        (T[3] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & ~TYP_SRC1 & TYP_SRC2) ? 3'b100 : 
                        (T[4] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & ~TYP_SRC1 & ~TYP_SRC2) ? 3'b100 : 
                        3'b100;
        assign RF_OutBSel = ((T[3] | T[4]) & D[0] ? 3'b101 : (T[2] & (D[12] | D[13] | D[16] | D[15] | D[21] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & TYP_SRC2) ?  {1'b0, IROut[1], IROut[0]} : 
                        (T[3] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & TYP_SRC1 & ~TYP_SRC2) ? 3'b100 :
                        (T[3] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & ~TYP_SRC1 & TYP_SRC2) ? {1'b0, IROut[1], IROut[0]} :  
                        (T[4] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & ~TYP_SRC1 & ~TYP_SRC2) ? 3'b101 : 3'b100);

        assign ARF_RegSel = (T[0] | T[1] | (T[4] & D[0]))  ? 3'b011 :  ((T[2] | T[3]) & (D[5] | D[6] | D[24]) & ~TYP_DST) | (T[3] & D[14] & ~TYP_DST) ? DEC_DEST[2:0] : 
                (T[2] |T[3]) & (D[3] | D[4]) ? 3'b110 : 
                (T[2] &(D[7] | D[8] | D[9] | D[10] | D[11]) & ~TYP_DST) | (T[2] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & TYP_SRC1 & TYP_SRC2 & ~TYP_DST) | (T[3] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & (TYP_SRC1 ^ TYP_SRC2) & ~TYP_DST) | (T[4] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & ~TYP_DST) ? DEC_DEST[2:0] : 
                ((T[2] | T[3]) & (D[18]  | D[32] | D[19] | D[33]) ) ? 3'b101 : 
                (T[3] & D[30]) ? (3'b110) : 
                (T[5] & D[30]) | (T[2] & D[31]) ? (3'b011) : 3'b111 ;
        assign ARF_FunSel = ((T[0] | T[1]  | (T[3] & D[5])? 3'b001 : (T[4] & D[0]) | (T[2] & (D[5] | D[24] | D[7] | D[8] | D[9] | D[10] | D[11] | D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & ~TYP_DST) | (T[3] & D[14]) | (T[3] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & ~TYP_DST) | (T[4] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29])) | (T[5] & D[30]) | (T[2] & D[31]) ?  3'b010 : (T[3] & D[6] ? 3'b010 : ((T[2] |T[3]) & (D[3] | D[18]  | D[32]) ? 3'b001 : ((T[2] | T[3]) & (D[4] | D[19] | D[33]) ? 3'b000 : 3'b011)))));
        assign ARF_OutCSel = (T[4] & D[0]) | (T[2] & D[30]) ? 2'b00 : 
                            (T[2] & (D[5] | D[24] | D[6] | D[7] | D[8] | D[9] | D[10] | D[11] | D[14]) & ~TYP_SRC1) ? {IROut[4], ~IROut[3]} : 
                            (T[2] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & TYP_SRC1 & ~TYP_SRC2) | (T[3] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & ~TYP_SRC1 & ~TYP_SRC2) ? {IROut[1], ~IROut[0]} :
                            (T[2] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & ~TYP_SRC1 & TYP_SRC2) | (T[2] & (D[21] | D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & ~TYP_SRC1 & ~TYP_SRC2) ? {IROut[4], ~IROut[3]}  : 2'b00;
        assign ARF_OutDSel = (T[0] | T[1]) ? 2'b00 : 
                            ((T[2] |T[3]) & (D[3] | D[4])) | ((T[3] |T[4]) & D[30]) | (T[2] & D[31]) ? 2'b11 : 
                            ((T[2] | T[3]) & (D[18]  | D[32]|D[19] | D[33])) ? (2'b10) :
                            2'b00; 
        
        assign Mem_WR = (T[2] | T[3]) & (D[4] |  | D[33]) | ((T[3] | T[4]) & D[30]);
        assign Mem_CS = ~(D[3] |D[4] | D[18] | D[19] | D[32] | D[33] | T[0] |T[1]); // D[18] & T[2]

        assign ALU_WF = (T[2] | T[3] | T[4]) & (D[24] | D[25] | D[26] | D[27] | D[28] | D[29]);

        
        //assign RSel = ;
        always @(posedge T[2]) begin
            #0.3;
            if(D[5] | D[6] |D[4] | D[19]  | D[33]| D[30])
                ALU_FunSel = 5'b10000;
            if((D[1] & ~ALUOutFlag[3]) | D[2] & ALUOutFlag[3])begin
                D[1] = 0;
                D[2] = 0;
                D[0] = 1;
            end
            if(D[7])   
                ALU_FunSel = 5'b11011; // lsl
            if(D[8])
                ALU_FunSel = 5'b11100; // lsr
            if(D[9])
                ALU_FunSel = 5'b11101; // asr
            if(D[10])
                ALU_FunSel = 5'b11110; // csl
            if(D[11])
                ALU_FunSel = 5'b11111; // csr
            if(D[12])   
                ALU_FunSel = 5'b10111; // and
            if(D[13])   
                ALU_FunSel = 5'b11000; // or
            if(D[14])   
                ALU_FunSel = 5'b10010; // not
            if(D[15]) 
                ALU_FunSel = 5'b11001; // xor
            if(D[16])   
                ALU_FunSel = 5'b11010; // nand
            if(D[21])
                ALU_FunSel = 5'b10100; // add
            if(D[22])
                ALU_FunSel = 5'b10101; // adc
            if(D[23])
                ALU_FunSel = 5'b10110; // sub
            if(D[25])
                ALU_FunSel = 5'b10100; // adds f
            if(D[26])
                ALU_FunSel = 5'b10110; // subs f
            if(D[27])
                ALU_FunSel = 5'b10111; // ands f
            if(D[28])
                ALU_FunSel = 5'b11000; // orrs f
            if(D[29])
                ALU_FunSel = 5'b11001; // xors f


        end
        // always @(posedge T[2]) begin
        //     #4;
        //         if(T[2] & D[5] & TYP_SRC1) ;
        //     //$display("SOMETHING D: %d", D[0]);
        // end
        always @ (posedge T[3]) begin
            if(D[0] | (D[1] & ~ALUOutFlag[3]) | (D[2] & ALUOutFlag[3]))    
                ALU_FunSel = 5'b10100;
            // if(D[21])
            //     ALU_FunSel = 5'b10100; // add
        end
        assign SC_Reset = ~Reset |(T[4] & (D[0])) | (T[5] & D[30])| 
                        (T[4] & (D[21] |D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & ~TYP_SRC1 & ~TYP_SRC2) | 
                        (T[3] & (D[3] | D[4] | D[5] | D[6] | D[14] | D[18]  | D[32]| D[19]  | D[33]| ( (D[21] |D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & (TYP_SRC1 ^ TYP_SRC2)))) | 
                        T[2] & (D[7] | D[8] | D[9] | D[10] | D[11] | D[17] | D[20] | D[24] | D[31] | ((D[21]|D[12] | D[13] | D[16] | D[15] |D[22] | D[23] | D[25] | D[26] | D[27] | D[28] | D[29]) & TYP_SRC1 & TYP_SRC2)) | 
                        (T[2] & D[1] & ALUOutFlag[3]) | (T[2] & D[2] & ~ALUOutFlag[3]);
    endmodule
    // D[0] BRA
    // D[1] BNE
    // D[2] BEQ
    // D[3] POP 
    // D[4] PSH
    // D[5] INC
    // D[6] DEC
    // D[7] LSL
    // D[8] LSr
    // D[9] ASR
    // D[10] CSL
    // D[11] CSR
    // D[12] AND tamam
    // D[13] ORR tamam
    // D[14] NOT tamam
    // D[15] XOR tamam
    // D[16] NAND tamam
    // D[17] MOVH
    // D[18] LDR tamamlandý ama test edilmedi
    // D[19] STR tamamlandý ama test edilmedi
    // D[20] MOVL
    // D[21] ADD 8 durumun 8'i çalýþýyor iki kez test edildi
    // D[22] ADC
    // D[23] SUB
    // D[24] MOVS flag'ler her zaman update olmayabilir
    // D[25] ADDS
    // D[26] SUBS
    // D[27] ANDS
    // D[28] ORRS
    // D[29] XORS 
    // D[30] BX test edilmedi
    // D[31]
    // D[32]
    // D[32]

