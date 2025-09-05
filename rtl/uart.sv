    module uart
    #(
        parameter DELAY_FRAMES = 234 // 27,000,000 (27Mhz) / 115200 Baud rate
    )
    (
        input clk,
        input uart_rx,
        input btn1,
        output uart_tx
    );
        
        logic [63:0] rnd_word;
        logic [7:0] valid;

        trng trng1 /*synthesis syn_preserve = 1*/(
            .clk(clk),
            .rnd_word(rnd_word),
            .valid(valid)   
        );
        
        reg [3:0] txState = 0;
        reg [24:0] txCounter = 0;
        reg [7:0] dataOut = 0;
        reg txPinRegister = 1;
        reg [2:0] txBitNumber = 0;
        reg [3:0] txByteCounter = 0;

        assign uart_tx = txPinRegister;
        
        localparam MEMORY_LENGTH = 16;
        reg [7:0] testMemory [15:0] /*synthesis syn_preserve = 1*/;

        always @(posedge clk) begin
            testMemory[0]  = (rnd_word[3:0]   < 10) ? (rnd_word[3:0]   + 8'h30) : (rnd_word[3:0]   + 8'h37); // Lower nibble of byte 0
            testMemory[1]  = (rnd_word[7:4]   < 10) ? (rnd_word[7:4]   + 8'h30) : (rnd_word[7:4]   + 8'h37); // Upper nibble of byte 0
            testMemory[2]  = (rnd_word[11:8]  < 10) ? (rnd_word[11:8]  + 8'h30) : (rnd_word[11:8]  + 8'h37); // Lower nibble of byte 1
            testMemory[3]  = (rnd_word[15:12] < 10) ? (rnd_word[15:12] + 8'h30) : (rnd_word[15:12] + 8'h37); // Upper nibble of byte 1
            testMemory[4]  = (rnd_word[19:16] < 10) ? (rnd_word[19:16] + 8'h30) : (rnd_word[19:16] + 8'h37); // Lower nibble of byte 2
            testMemory[5]  = (rnd_word[23:20] < 10) ? (rnd_word[23:20] + 8'h30) : (rnd_word[23:20] + 8'h37); // Upper nibble of byte 2
            testMemory[6]  = (rnd_word[27:24] < 10) ? (rnd_word[27:24] + 8'h30) : (rnd_word[27:24] + 8'h37); // Lower nibble of byte 3
            testMemory[7]  = (rnd_word[31:28] < 10) ? (rnd_word[31:28] + 8'h30) : (rnd_word[31:28] + 8'h37); // Upper nibble of byte 3
            testMemory[8]  = (rnd_word[35:32] < 10) ? (rnd_word[35:32] + 8'h30) : (rnd_word[35:32] + 8'h37); // Lower nibble of byte 4
            testMemory[9]  = (rnd_word[39:36] < 10) ? (rnd_word[39:36] + 8'h30) : (rnd_word[39:36] + 8'h37); // Upper nibble of byte 4
            testMemory[10] = (rnd_word[43:40] < 10) ? (rnd_word[43:40] + 8'h30) : (rnd_word[43:40] + 8'h37); // Lower nibble of byte 5
            testMemory[11] = (rnd_word[47:44] < 10) ? (rnd_word[47:44] + 8'h30) : (rnd_word[47:44] + 8'h37); // Upper nibble of byte 5
            testMemory[12] = (rnd_word[51:48] < 10) ? (rnd_word[51:48] + 8'h30) : (rnd_word[51:48] + 8'h37); // Lower nibble of byte 6
            testMemory[13] = (rnd_word[55:52] < 10) ? (rnd_word[55:52] + 8'h30) : (rnd_word[55:52] + 8'h37); // Upper nibble of byte 6
            testMemory[14] = (rnd_word[59:56] < 10) ? (rnd_word[59:56] + 8'h30) : (rnd_word[59:56] + 8'h37); // Lower nibble of byte 7
            testMemory[15] = (rnd_word[63:60] < 10) ? (rnd_word[63:60] + 8'h30) : (rnd_word[63:60] + 8'h37); // Upper nibble of byte 7
        end
            
        reg [3:0] txState = 0;
        reg [12:0] rxCounter = 0;
        reg [2:0] rxBitNumber = 0;
        reg [7:0] dataIn = 0;
        reg byteReady = 0;

        localparam TX_STATE_IDLE = 0;
        localparam TX_STATE_START_BIT = 1;
        localparam TX_STATE_WRITE = 2;
        localparam TX_STATE_STOP_BIT = 3;
        localparam TX_STATE_DEBOUNCE = 4;
        
        always @(posedge clk) begin
            case (txState)
                TX_STATE_IDLE: begin
                    if (valid != 0) begin
                        txState <= TX_STATE_START_BIT;
                        txCounter <= 0;
                        txByteCounter <= 0;
                    end
                    else begin
                        txPinRegister <= 1;
                    end
                end 
                TX_STATE_START_BIT: begin
                    txPinRegister <= 0;
                    if ((txCounter + 1) == DELAY_FRAMES) begin
                        txState <= TX_STATE_WRITE;
                        dataOut <= testMemory[txByteCounter];
                        txBitNumber <= 0;
                        txCounter <= 0;
                    end else 
                        txCounter <= txCounter + 1;
                end
                TX_STATE_WRITE: begin
                    txPinRegister <= dataOut[txBitNumber];
                    if ((txCounter + 1) == DELAY_FRAMES) begin
                        if (txBitNumber == 3'b111) begin
                            txState <= TX_STATE_STOP_BIT;
                        end else begin
                            txState <= TX_STATE_WRITE;
                            txBitNumber <= txBitNumber + 1;
                        end
                        txCounter <= 0;
                    end else 
                        txCounter <= txCounter + 1;
                end
                TX_STATE_STOP_BIT: begin
                    txPinRegister <= 1;
                    if ((txCounter + 1) == DELAY_FRAMES) begin
                        if (txByteCounter == MEMORY_LENGTH - 1) begin
                            txState <= TX_STATE_DEBOUNCE;
                        end else begin
                            txByteCounter <= txByteCounter + 1;
                            txState <= TX_STATE_START_BIT;
                        end
                        txCounter <= 0;
                    end else 
                        txCounter <= txCounter + 1;
                end
                TX_STATE_DEBOUNCE: begin
                    if (txCounter == 23'b111111111111111111) begin
                            txState <= TX_STATE_IDLE;
                    end else
                        txCounter <= txCounter + 1;
                end
            endcase
        end
    endmodule