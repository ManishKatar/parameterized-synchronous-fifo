`timescale 1ns/1ps

module sysc_fifo #(
    parameter DATA_WIDTH      = 8, 
              DEPTH           = 16, 
              ALMOST_FULL_T   = 14, 
              ALMOST_EMPTY_T  = 2
)(
    input wire                    clk, rst_n, wr_en, rd_en,
    input wire [DATA_WIDTH -1 :0] wr_data,
    output reg [DATA_WIDTH -1 :0] rd_data,
    output wire                   full, empty,       
    output wire                   almost_full, almost_empty, 
    output reg                    overflow, underflow  
);

    localparam ADDR_WIDTH = $clog2(DEPTH);
      
    reg [DATA_WIDTH -1:0] mem[DEPTH-1 :0];
    reg [ADDR_WIDTH :0]   wr_ptr, rd_ptr;

    /* Fixed: This must be a wire vector, not an unpacked array */
    wire [ADDR_WIDTH :0]  fifo_count;

    wire wr_valid = wr_en && !full;
    wire rd_valid = rd_en && !empty;
      
    always @(posedge clk) begin
        if(!rst_n) begin 
            wr_ptr <= 0;
        end else if (wr_valid) begin
            mem[wr_ptr[ADDR_WIDTH -1 : 0]] <= wr_data;
            wr_ptr                         <= wr_ptr + 1'b1;
        end
    end
      
    always @(posedge clk) begin
        if(!rst_n) begin  
            rd_ptr  <= 0; 
            rd_data <= {DATA_WIDTH{1'b0}};
        end else if (rd_valid) begin
            rd_data <= mem[rd_ptr[ADDR_WIDTH-1:0]];
            rd_ptr  <= rd_ptr + 1'b1;
        end
    end
      
    assign fifo_count   = wr_ptr - rd_ptr; 
    assign almost_full  = (fifo_count > ALMOST_FULL_T);
    assign almost_empty = (fifo_count < ALMOST_EMPTY_T);

    assign empty = (rd_ptr == wr_ptr);
    assign full  = (wr_ptr[ADDR_WIDTH -1 :0] == rd_ptr[ADDR_WIDTH-1:0]) && 
                   (wr_ptr[ADDR_WIDTH]       != rd_ptr[ADDR_WIDTH]);

    always @(posedge clk) begin
        if(!rst_n) begin 
            overflow  <= 1'b0; 
            underflow <= 1'b0; 
        end else begin
            if(wr_en && full) begin
                overflow <= 1'b1;
            end
            if(rd_en && empty) begin 
                underflow <= 1'b1;
            end
        end
    end

endmodule