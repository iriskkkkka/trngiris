module trng (
    input  logic clk,
    output logic [63:0] rnd_word /*synthesis syn_preserve=1*/,
    output logic [7:0]  valid /*synthesis syn_preserve=1*/ 
);

    localparam cycle_count = 200;
    logic [63:0] rnd_word_reg;

    genvar i;
    generate
        for (i = 0; i < 8; i++) begin : g_trng
            logic [7:0] counter /*synthesis syn_preserve=1*/;
            logic enable_trng /*synthesis syn_preserve=1*/;
            logic [7:0] data_byte /*synthesis syn_preserve=1*/;
            logic data_valid /*synthesis syn_preserve=1*/;

            // Counter and enable logic for each instance
            always @(posedge clk) begin
                if (counter == cycle_count) begin
                    counter = 0;
                    enable_trng = 1;
                end else if (data_valid) begin
                    enable_trng = 0;
                    counter = 0;
                end else begin
                    counter = counter + 1;
                    enable_trng = enable_trng;
                end
            end

            neoTRNG #(
                .NUM_CELLS(3),
                .NUM_INV_START(3),   
                .NUM_RAW_BITS(16),    
                .SIM_MODE(1'b0)       
            ) u_neoTRNG /*synthesis syn_preserve=1*/(
                .clk_i    (clk),
                .rstn_i   (1'b1),     
                .enable_i (enable_trng),    
                .valid_o  (data_valid),
                .data_o   (data_byte)
            );

            // Assign valid bit
            assign valid[i] = data_valid;

            // Update rnd_word_reg only when data_valid is high
            always @(posedge clk) begin
                if (data_valid) begin
                    rnd_word_reg[i*8+7:i*8] <= data_byte;
                end
            end
        end
    endgenerate

    // Assign internal register to output
    assign rnd_word = rnd_word_reg;

endmodule