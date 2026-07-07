`timescale 1ns/1ps

module sync_fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter DEPTH = 16;
    parameter ALMOST_FULL_T = 14;
    parameter ALMOST_EMPTY_T = 2;

    reg                     clk;
    reg                     rst_n;
    reg                     wr_en;
    reg                     rd_en;
    reg  [DATA_WIDTH-1:0]   wr_data;
    
    wire [DATA_WIDTH-1:0]   rd_data; 
    wire                    underflow;
    wire                    overflow;
    wire                    full;
    wire                    empty;
    wire                    almost_full;
    wire                    almost_empty;

    sysc_fifo #(
        .DATA_WIDTH(DATA_WIDTH), 
        .DEPTH(DEPTH), 
        .ALMOST_FULL_T(ALMOST_FULL_T), 
        .ALMOST_EMPTY_T(ALMOST_EMPTY_T)
    ) dut (  
        .clk(clk), 
        .rst_n(rst_n), 
        .wr_en(wr_en), 
        .rd_en(rd_en), 
        .wr_data(wr_data), 
        .underflow(underflow), 
        .overflow(overflow), 
        .full(full), 
        .empty(empty), 
        .almost_full(almost_full), 
        .almost_empty(almost_empty), 
        .rd_data(rd_data) 
    ); 
 
    always begin
        #5 clk = ~clk;
    end
  
    reg [DATA_WIDTH-1:0] expected_queue [127:0];
    integer queue_head = 0;
    integer queue_tail = 0;
    integer i = 0;
  
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, sync_fifo_tb);
    
        clk     = 0;
        rst_n   = 0;
        wr_en   = 0;
        rd_en   = 0;
        wr_data = 0;
    
        /* Initialization and Reset Verification */
        #20;
        rst_n = 1;
        #10;
    
        if (!empty || full) begin
            $display("ERROR: Failed to reset cleanly");
            $finish;
        end
    
        /* Single Element Write Phase */
        @(negedge clk);
        wr_en   = 1;
        wr_data = 8'hA5;
        $display("Writing single data in fifo: %h", wr_data);
    
        expected_queue[queue_tail] = wr_data;
        queue_tail = queue_tail + 1'b1;
    
        @(negedge clk);
        wr_en = 0;
        #1;
    
        /* Single Element Read Phase */
        @(negedge clk);
        rd_en = 1;
    
        @(posedge clk);
        #1;
    
        if (rd_data != expected_queue[queue_head]) begin
            $display("ERROR: Data mismatch! Expected: %h, Got: %h", expected_queue[queue_head], rd_data);
        end else begin
            $display("SUCCESS: Data matches: %h", rd_data);
        end
    
        queue_head = queue_head + 1'b1;
    
        @(negedge clk);
        rd_en = 0;
        #20;
    
        /* Burst Fill Capacity Check Phase */
        for (i = 0; i < DEPTH; i = i + 1) begin
            @(negedge clk);
            if (!full) begin
                wr_en   = 1;
                wr_data = $random & 8'hFF; 
                $display("[BURST WRITE %0d] Data: %h", i, wr_data);
        
                expected_queue[queue_tail] = wr_data;
                queue_tail = queue_tail + 1;
            end
        end
    
        @(negedge clk);
        wr_en = 0;
        #2;
    
        if (full === 1'b1) begin
            $display("SUCCESS: FIFO is full and flag correctly asserted.");
        end else begin
            $display("ERROR: FIFO should be full but flag is low.");
        end

        #50;
        $display("TEST SESSION COMPLETE.");
        
    
  
  // burst empty
  
  $display("trying to empty fifo");
  
  for( i=0; i< DEPTH  ; i=i+1)begin
    
    @(negedge clk);
    
    if(!empty)begin
      
    	rd_en=1;
      
      @(posedge clk);
      #1;
      if(rd_data!==expected_queue[queue_head])begin
        $display("	ERROR : data mismatch at index %0d , Expected :%h , got : %h" , i , expected_queue[queue_head] , rd_data);
      end else begin
        $display(" SUCCESS: burst read %0d  is %h " , i , rd_data);
      end
      
      
      queue_head = queue_head +1 ;
    end
  end
  
  @(negedge clk);

  rd_en=0;
  
  #2;
  
  if(empty ==1'b1) begin
    $display(" success : fifo is completely empty");
  end else begin
    $display(" error : fifo can not be  completely empty"); 
  end
  
  
  // underflow corner case 
  
  
      @(negedge clk);
  rd_en=1;
  
      @(negedge clk); 
  rd_en =0;
  #2;
  
  if(underflow ==1'b1)begin
    $display (" success : underflow sticky flag works");
  end else begin
    $display(" error : underflow flag failed to trigger");
    
  end
  
  // refill and force overflow
  
      for( i=0 ; i < DEPTH  ; i=i+1) begin
    @(negedge clk)
    	wr_en=1;
    	wr_data = $random & 8'hff;
  end
  
  @(negedge clk);
  wr_en =1;
  wr_data = 8'hff;
  
  @(negedge clk)
  wr_en=0;
  #2;
  
  if(overflow == 1'b1)begin
    $display("success : overflow flag detected overflow ");
  end else begin
    $display(" error : overflow flag did not trigger");
    
  end
  
  #50;
  $display ("all corner cases complete");
  $finish;
  
  end

 
  
  

endmodule