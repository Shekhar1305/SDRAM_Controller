//module tb_sdram_init;

//    // Clock and reset
//  reg sys_clk   = 0;
//  reg sys_rst_n = 0;

//  always #5 sys_clk = ~sys_clk; // 100MHz clock

//  initial begin
//    sys_rst_n = 1'b0;
//    repeat(3) @(posedge sys_clk);
//    sys_rst_n = 1'b1;
//  end

//  // --------------------------------------------------
//  // SDRAM Initialization Module Signals
//  // --------------------------------------------------
//  wire [3:0]  init_cmd;
//  wire [1:0]  init_ba;
//  wire [11:0] init_addr;
//  wire        init_done;
//  wire        ar_req;
//  // SDRAM Initialization Module Instance
//  sdram_init sdram_init_inst (
//    .core_clk     (sys_clk),        // System clock
//    .core_rst_n   (sys_rst_n),       // Active-low reset
//    .init_cmd    (init_cmd),     // Command output
//    .init_ba     (init_ba),      // Bank address output
//    .init_addr   (init_addr),    // Address bus output
//    .init_comp   (init_done)     // Initialization done signal
//  );
     
//    // lmr inputs
//    reg         lmr_en;
//    reg [2:0]   burst_len;
//    reg [2:0]   cas_lat;
//    reg [1:0]   op_mode;
//    reg         wr_burst_mode, burst_type;
    
//    // lmr outputs
//    wire        lmr_end;
//    wire [3:0]  lmr_cmdo;
//    wire [1:0]  lmr_bao;
//    wire [11:0] lmr_addro;
    
    
//    reg         sref_en;

//    // sref outputs
//    wire        sref_end;
//    wire [3:0]  sref_cmdo;
//    wire [1:0]  sref_bao;
//    wire [11:0] sref_addro;

//    reg         ar_en;

//    // aref outputs
//    wire        ar_end;
//    wire [3:0]  ar_cmdo;
//    wire [1:0]  ar_bao;
//    wire [11:0] ar_addro;

//    // Signals to SDRAM model
//    reg [3:0]  sdram_cmd;
//    reg [1:0]  sdram_ba;
//    reg [11:0] sdram_addr;
//    wire [15:0] sdram_data;
//    wire sref_cke, lmr_cke;
//    reg sdram_cke;
//    wire [5:0] sdram_out_sel;
//    reg sref_sel;
//    // DUT instantiation
//    sdram_aref_gen dut (
//        .core_clk(sys_clk),
//        .core_rst_n(sys_rst_n),
//        .init_done(init_done),
//        .ar_en(ar_en),
//        .ar_comp(ar_end),
//        .ar_cmd(ar_cmdo),
//        .ar_ba(ar_bao),
//        .ar_addr(ar_addro),
//        .ar_req(ar_req)
//    );
    
//    sdram_sref dut2 (
//        .core_clk(sys_clk),
//        .core_rst_n(sys_rst_n),
//        .init_done(init_done),
//        .sref_en(sref_en),
//        .sref_comp(sref_end),
//        .sref_cmd(sref_cmdo),
//        .sref_ba(sref_bao),
//        .sref_addr(sref_addro),
//        .sref_cke(sref_cke)
//    );
    
//    sdram_lmr dut3(
//        .core_clk      (sys_clk),
//        .core_rst_n    (sys_rst_n),
//        .init_done     (init_done),
//        .burst_len     (burst_len),
//        .cas_lat       (cas_lat),
//        .burst_type    (burst_type),
//        .op_mode       (op_mode),
//        .wr_burst_mode (wr_burst_mode),
//        .lmr_en        (lmr_en),
//        .lmr_cmd       (lmr_cmdo),
//        .lmr_ba        (lmr_bao),
//        .lmr_addr      (lmr_addro),
//        .lmr_comp      (lmr_end),
//        .lmr_cke       (lmr_cke)
//    );
    
//    // wr mode
//    reg         wr_en;
//    reg [9:0]   wr_burst_len;
//    reg [11:0]  wr_row_in;
//    reg [7:0]   wr_column_in;
//    reg [1:0]   wr_ba_in;
//    reg [2:0]   cmd_burst_len;
//    reg         auto_prechrg, wr_dqm_in;
//    reg [15:0]  wr_data_in;
    
//    // wr outputs
//    wire        wr_end;
//    wire [3:0]  wr_cmdo;
//    wire [1:0]  wr_bao;
//    wire [11:0] wr_addro;
//    wire        wr_dqm;
//    wire        wr_busy;
//    wire        wr_cke;
//    wire        wr_dqm_out;
//    reg [15:0] wr_data_out;   
    
    
//    sdram_write sdram_wr (
//        .core_clk       (sys_clk),
//        .core_rst_n     (sys_rst_n),
//        .init_done(     init_done),
//        .wr_burst_len   (wr_burst_len),
//        .wr_row_in      (wr_row_in),
//        .wr_column_in   (wr_column_in),
//        .wr_ba_in       (wr_ba_in),
//        .cmd_burst_len  (cmd_burst_len),
//        .auto_prechrg   (auto_prechrg),
//        .wr_data_in     (wr_data_in),
//        .wr_dqm_in      (wr_dqm_in),
//        .wr_en          (wr_en),
//        .wr_busy        (wr_busy),
//        .wr_cmd         (wr_cmdo),
//        .wr_ba          (wr_bao),
//        .wr_addr        (wr_addro),
//        .wr_comp        (wr_end),
//        .wr_cke         (wr_cke),
//        .wr_dqm_out     (wr_dqm_out),
//        .wr_data_out    (wr_data_out)
//    );   
    
//    // rd mode
//    reg         rd_en;
    
//    // rd outputs
//    wire        rd_end;
//    wire [3:0]  rd_cmdo;
//    wire [1:0]  rd_bao;
//    wire [11:0] rd_addro;
//    wire        rd_dqm;
//    wire        rd_valid;
//    wire        rd_cke;
//    wire        rd_dqm_out;
//    reg [15:0] rd_data_in;
//    wire [15:0] rd_data_out; 
//    wire [15:0] mem_data;
    
    
//    sdram_read sdram_rd(
//    .core_clk     (sys_clk),      
//    .core_rst_n   (sys_rst_n),    
//    .init_done    (init_done),     
//    .rd_burst_len (wr_burst_len), 
//    .rd_row_in    (wr_row_in),    
//    .rd_column_in (wr_column_in), 
//    .rd_ba_in     (wr_ba_in),     
//    .cmd_burst_len(cmd_burst_len),
//    .cas_lat      (cas_lat),
//    .auto_prechrg  (auto_prechrg),
//    .rd_data_in    (rd_data_in),  
//    .rd_dqm_in     (wr_dqm_in),   
//    .rd_en         (rd_en),       
//    .rd_data_valid (rd_valid),     
//    .rd_cmd        (rd_cmdo),     
//    .rd_ba         (rd_bao),      
//    .rd_addr       (rd_addro),    
//    .rd_comp       (rd_end),      
//    .rd_cke        (rd_cke),      
//    .rd_dqm_out    (rd_dqm_out),  
//    .rd_data_out   (rd_data_out)  
//    );              
    
    
    
    
    
//    // Initialization block
//    initial begin
//        sys_rst_n = 0;
//        ar_en = 0;
//        sref_en = 0;
//        lmr_en = 0;     
//        sref_sel = 0; 
//        wr_en    = 0;  
//        rd_en = 0;      
//        burst_len = 3'b001;                
//        cas_lat   = 3'b010;            
//        op_mode   = 2'b00;  
//        wr_row_in = 12'b000000000001;
//        wr_column_in = 8'b00000001;
//        auto_prechrg = 1'b0;
//        wr_burst_len = 10'd8;               
//        wr_burst_mode = 0;
//        wr_dqm_in = 0;
//        wr_ba_in = 2'b01;
//        cmd_burst_len = 3'b111;
//        burst_type = 0; 
        
        
        
        
        
//        #30;
//        sys_rst_n = 1;

//        // Wait for few clocks, then set init_done
//        repeat(3) @(posedge sys_clk);

//        // Enable auto-refresh
//        wait( init_done ==1);

//    // Wait until SDRAM controller completes burst write
//         @(posedge sys_clk);
//        ar_en = 1;

//        // Wait for auto-refresh to complete
//        wait(ar_end == 1);
//        ar_en = 0;
//        @(posedge sys_clk);
//        sref_en = 1;
//        sref_sel = 1;
//        #300
        
//        sref_en = 0;
//        // Wait for auto-refresh to complete
//        wait(sref_end == 1);
//        sref_sel = 0;
//        @(posedge sys_clk);
//        lmr_en = 1;
        
//        wait(lmr_end == 1);
//        lmr_en = 0;
//        @(posedge sys_clk);
//        lmr_en = 1;
//        burst_len = 3'b111;                
//        cas_lat   = 3'b011;            
//        op_mode   = 2'b00;                   
//        wr_burst_mode = 0;
//        burst_type = 0; 
//        @(posedge sys_clk);
//        wait(lmr_end == 1);
//        lmr_en = 0;
//        @(posedge sys_clk);
//        wr_en = 1;
//        wait(wr_busy == 0);
//        wr_data_in = 16'h01;
//        @(posedge sys_clk);
    
//        // Send remaining 7 data words
//        repeat(7) begin
//          wait(wr_busy == 0);
//          wr_data_in = wr_data_in + 1;
//          @(posedge sys_clk);
//        end

//    // Deassert write enable after last data
//        @(posedge sys_clk);
//        wait(wr_end);
//        wr_en = 0;
//        @(posedge sys_clk);
//        rd_en = 1;
        
//        @(posedge sys_clk);
//        wait(rd_end);
//        rd_en = 0;
//        @(posedge sys_clk);
//        lmr_en = 1;
//        burst_len = 3'b010;                
//        cas_lat   = 3'b011;            
//        op_mode   = 2'b00;                   
//        wr_burst_mode = 0;
//        burst_type = 0; 
//        @(posedge sys_clk);
//        wait(lmr_end == 1);
//        lmr_en = 0;
//        @(posedge sys_clk);
//        wr_row_in = 12'b000000000111;
//        wr_column_in = 8'b00000101;
//        auto_prechrg = 1'b0;
//        wr_burst_len = 10'd4;               
//        wr_burst_mode = 0;
//        wr_dqm_in = 0;
//        wr_ba_in = 2'b10;
//        cmd_burst_len = 3'b010;
//        burst_type = 0; 
//        @(posedge sys_clk);
//    // Wait until SDRAM controller completes burst write
//        wr_en = 1;
//        wait(wr_busy == 0);
//        wr_data_in = 16'h11;
//        @(posedge sys_clk);
    
//        // Send remaining 7 data words
//        repeat(3) begin
//          wait(wr_busy == 0);
//          wr_data_in = wr_data_in + 1;
//          @(posedge sys_clk);
//        end

//    // Deassert write enable after last data
//        @(posedge sys_clk);
//        wait(wr_end);
//        wr_en = 0;
//        @(posedge sys_clk);
//        wr_row_in = 12'b000000000111;
//        wr_column_in = 8'b00000010;
//        auto_prechrg = 1'b1;
//        wr_burst_len = 10'd4;               
//        wr_burst_mode = 0;
//        wr_dqm_in = 0;
//        wr_ba_in = 2'b00;
//        cmd_burst_len = 3'b010;
//        burst_type = 0; 
//        @(posedge sys_clk);
//        wr_en = 1;
//        wait(wr_busy == 0);
//        wr_data_in = 16'h11;
//        @(posedge sys_clk);
    
//        // Send remaining 7 data words
//        repeat(3) begin
//          wait(wr_busy == 0);
//          wr_data_in = wr_data_in + 1;
//          @(posedge sys_clk);
//        end

//    // Deassert write enable after last data
//        @(posedge sys_clk);
//        wait(wr_end);
//        wr_en = 0;
//         @(posedge sys_clk);
//        wr_row_in = 12'b000000000011;
//        wr_column_in = 8'b00000000;
//        auto_prechrg = 1'b0;
//        wr_burst_len = 10'd4;               
//        wr_burst_mode = 0;
//        wr_dqm_in = 0;
//        wr_ba_in = 2'b00;
//        cmd_burst_len = 3'b010;
//        burst_type = 0; 
//        @(posedge sys_clk);
//        wr_en = 1;
//        wait(wr_busy == 0);
//        wr_data_in = 16'h11;
//        @(posedge sys_clk);
    
//        // Send remaining 7 data words
//        repeat(3) begin
//          wait(wr_busy == 0);
//          wr_data_in = wr_data_in + 1;
//          @(posedge sys_clk);
//        end

//    // Deassert write enable after last data
//        @(posedge sys_clk);
//        wait(wr_end);
//        wr_en = 0;
//    // End simulation
//    $finish;
//    end
    
    
//    assign sdram_out_sel = {init_done, ar_en, sref_sel, lmr_en , wr_en, rd_en};
//    // Command/address routing: only valid after init_done

    
//always @(*) begin
//    case (sdram_out_sel)

//        6'b000000: begin
//            sdram_cmd  = init_cmd;
//            sdram_ba   = init_ba;
//            sdram_addr = init_addr;
//            sdram_cke  = 1'b1;
//        end

//        6'b110000: begin
//            sdram_cmd  = ar_cmdo;
//            sdram_ba   = ar_bao;
//            sdram_addr = ar_addro;
//            sdram_cke  = 1'b1;
//        end

//        6'b101000: begin
//            sdram_cmd  = sref_cmdo;
//            sdram_ba   = sref_bao;
//            sdram_addr = sref_addro;
//            sdram_cke  = sref_cke;
//        end

//        6'b100100: begin
//            sdram_cmd  = lmr_cmdo;
//            sdram_ba   = lmr_bao;
//            sdram_addr = lmr_addro;
//            sdram_cke  = lmr_cke;
//        end
//        6'b100010: begin
//            sdram_cmd  = wr_cmdo;
//            sdram_ba   = wr_bao;
//            sdram_addr = wr_addro;
//            sdram_cke  = wr_cke;
            
//        end
//         6'b100001: begin
//            sdram_cmd  = rd_cmdo;
//            sdram_ba   = rd_bao;
//            sdram_addr = rd_addro;
//            sdram_cke  = wr_cke;
//        end

//        default: begin
//            sdram_cmd  = 4'd7;
//            sdram_ba   = 2'b11;
//            sdram_addr = 12'hFFF; // adjust width if needed
//            sdram_cke  = 1'b1;
//        end

//    endcase
//end
//assign sdram_data = 

//    // SDRAM model instantiation
//    sdram_model_plus sdram_model_plus_inst (
//        .Dq(sdram_data),                       // Not connected for now
//        .Addr(sdram_addr),
//        .Ba(sdram_ba),
//        .Clk(sys_clk),
//        .Cke(sdram_cke),
//        .Cs_n(sdram_cmd[3]),
//        .Ras_n(sdram_cmd[2]),
//        .Cas_n(sdram_cmd[1]),
//        .We_n(sdram_cmd[0]),
//        .Dqm(4'b0000),
//        .Debug(1'b1)
//    );

//endmodule
module tb_sdram_init;

    // Clock and reset
    reg sys_clk   = 0;
    reg sys_rst_n = 0;

    always #5 sys_clk = ~sys_clk; // 100MHz clock

    initial begin
        sys_rst_n = 1'b0;
        repeat(3) @(posedge sys_clk);
        sys_rst_n = 1'b1;
    end

    // --------------------------------------------------
    // SDRAM Initialization Module Signals
    // --------------------------------------------------
    wire [3:0]  init_cmd;
    wire [1:0]  init_ba;
    wire [11:0] init_addr;
    wire        init_done;
    wire        ar_req;

    // SDRAM data bus
    wire [15:0] sdram_data;

    // SDRAM Initialization Module Instance
    sdram_init sdram_init_inst (
        .core_clk   (sys_clk),
        .core_rst_n (sys_rst_n),
        .init_cmd   (init_cmd),
        .init_ba    (init_ba),
        .init_addr  (init_addr),
        .init_comp  (init_done)
    );

    // --------------------------------------------------
    // LMR Signals
    // --------------------------------------------------
    reg         lmr_en;
    reg [2:0]   burst_len;
    reg [2:0]   cas_lat;
    reg [1:0]   op_mode;
    reg         wr_burst_mode, burst_type;

    wire        lmr_end;
    wire [3:0]  lmr_cmdo;
    wire [1:0]  lmr_bao;
    wire [11:0] lmr_addro;

    // --------------------------------------------------
    // Self Refresh Signals
    // --------------------------------------------------
    reg         sref_en;

    wire        sref_end;
    wire [3:0]  sref_cmdo;
    wire [1:0]  sref_bao;
    wire [11:0] sref_addro;

    // --------------------------------------------------
    // Auto Refresh Signals
    // --------------------------------------------------
    reg         ar_en;

    wire        ar_end;
    wire [3:0]  ar_cmdo;
    wire [1:0]  ar_bao;
    wire [11:0] ar_addro;

    // --------------------------------------------------
    // SDRAM Command Routing Signals
    // --------------------------------------------------
    reg [3:0]  sdram_cmd;
    reg [1:0]  sdram_ba;
    reg [11:0] sdram_addr;

    wire sref_cke, lmr_cke;
    reg  sdram_cke;

    wire [5:0] sdram_out_sel;

    reg sref_sel;

    // --------------------------------------------------
    // Auto Refresh DUT
    // --------------------------------------------------
    sdram_aref_gen dut (
        .core_clk   (sys_clk),
        .core_rst_n (sys_rst_n),
        .init_done  (init_done),
        .ar_en      (ar_en),
        .ar_comp    (ar_end),
        .ar_cmd     (ar_cmdo),
        .ar_ba      (ar_bao),
        .ar_addr    (ar_addro),
        .ar_req     (ar_req)
    );

    // --------------------------------------------------
    // Self Refresh DUT
    // --------------------------------------------------
    sdram_sref dut2 (
        .core_clk   (sys_clk),
        .core_rst_n (sys_rst_n),
        .init_done  (init_done),
        .sref_en    (sref_en),
        .sref_comp  (sref_end),
        .sref_cmd   (sref_cmdo),
        .sref_ba    (sref_bao),
        .sref_addr  (sref_addro),
        .sref_cke   (sref_cke)
    );

    // --------------------------------------------------
    // LMR DUT
    // --------------------------------------------------
    sdram_lmr dut3(
        .core_clk      (sys_clk),
        .core_rst_n    (sys_rst_n),
        .init_done     (init_done),
        .burst_len     (burst_len),
        .cas_lat       (cas_lat),
        .burst_type    (burst_type),
        .op_mode       (op_mode),
        .wr_burst_mode (wr_burst_mode),
        .lmr_en        (lmr_en),
        .lmr_cmd       (lmr_cmdo),
        .lmr_ba        (lmr_bao),
        .lmr_addr      (lmr_addro),
        .lmr_comp      (lmr_end),
        .lmr_cke       (lmr_cke)
    );

    // --------------------------------------------------
    // WRITE Signals
    // --------------------------------------------------
    reg         wr_en;
    reg [9:0]   wr_burst_len;
    reg [11:0]  wr_row_in;
    reg [7:0]   wr_column_in;
    reg [1:0]   wr_ba_in;
    reg [2:0]   cmd_burst_len;
    reg         auto_prechrg, wr_dqm_in;
    reg [15:0]  wr_data_in;
    reg         wr_wait;

    wire        wr_end;
    wire [3:0]  wr_cmdo;
    wire [1:0]  wr_bao;
    wire [11:0] wr_addro;
    wire        wr_dqm;
    wire        wr_busy;
    wire        wr_cke;
    wire        wr_dqm_out;
    wire        wr_error;

    // IMPORTANT CHANGE
    wire [15:0] wr_data_out;

    sdram_write sdram_wr (
        .core_clk       (sys_clk),
        .core_rst_n     (sys_rst_n),
        .init_done      (init_done),
        .wr_burst_len   (wr_burst_len),
        .wr_row_in      (wr_row_in),
        .wr_column_in   (wr_column_in),
        .wr_ba_in       (wr_ba_in),
        .cmd_burst_len  (cmd_burst_len),
        .auto_prechrg   (auto_prechrg),
        .wr_wait        (wr_wait),
        .wr_data_in     (wr_data_in),
        .wr_dqm_in      (wr_dqm_in),
        .wr_en          (wr_en),
        .wr_busy        (wr_busy),
        .wr_cmd         (wr_cmdo),
        .wr_ba          (wr_bao),
        .wr_addr        (wr_addro),
        .wr_comp        (wr_end),
        .wr_cke         (wr_cke),
        .wr_dqm_out     (wr_dqm_out),
        .wr_error       (wr_error),
        .wr_data_out    (wr_data_out)
    );

    // --------------------------------------------------
    // READ Signals
    // --------------------------------------------------
    reg         rd_en;
    reg         rd_wait;
    wire        rd_end;
    wire [3:0]  rd_cmdo;
    wire [1:0]  rd_bao;
    wire [11:0] rd_addro;
    wire        rd_dqm;
    wire        rd_valid;
    wire        rd_cke;
    wire        rd_dqm_out;
    wire        rd_error;
    // IMPORTANT CHANGE
    wire [15:0] rd_data_in;

    wire [15:0] rd_data_out;
    wire [15:0] mem_data;

    sdram_read sdram_rd(
        .core_clk      (sys_clk),
        .core_rst_n    (sys_rst_n),
        .init_done     (init_done),
        .rd_burst_len  (wr_burst_len),
        .rd_row_in     (wr_row_in),
        .rd_column_in  (wr_column_in),
        .rd_ba_in      (wr_ba_in),
        .cmd_burst_len (cmd_burst_len),
        .cas_lat       (cas_lat),
        .rd_wait       (rd_wait),
        .auto_prechrg  (auto_prechrg),
        .rd_data_in    (rd_data_in),
        .rd_dqm_in     (wr_dqm_in),
        .rd_en         (rd_en),
        .rd_data_valid (rd_valid),
        .rd_cmd        (rd_cmdo),
        .rd_ba         (rd_bao),
        .rd_addr       (rd_addro),
        .rd_comp       (rd_end),
        .rd_cke        (rd_cke),
        .rd_dqm_out    (rd_dqm_out),
        .rd_error      (rd_error),
        .rd_data_out   (rd_data_out)
    );

    // --------------------------------------------------
    // Initialization/Test Sequence
    // --------------------------------------------------
    initial begin

        sys_rst_n = 0;

        ar_en      = 0;
        sref_en    = 0;
        lmr_en     = 0;
        sref_sel   = 0;
        wr_en      = 0;
        rd_en      = 0;
        wr_wait    = 0;
        rd_wait = 0;

        burst_len      = 3'b001;
        cas_lat        = 3'b010;
        op_mode        = 2'b00;
        wr_burst_mode  = 0;
        burst_type     = 0;

        wr_row_in      = 12'b000000000001;
        wr_column_in   = 8'b00000001;
        auto_prechrg   = 1'b0;
        wr_burst_len   = 10'd8;
        wr_dqm_in      = 0;
        wr_ba_in       = 2'b01;
        cmd_burst_len  = 3'b111;

        #30;
        sys_rst_n = 1;

        repeat(3) @(posedge sys_clk);

        wait(init_done == 1);

        // --------------------------------------------
        // AUTO REFRESH
        // --------------------------------------------
        @(posedge sys_clk);
        ar_en = 1;

        wait(ar_end == 1);

        ar_en = 0;

        // --------------------------------------------
        // SELF REFRESH
        // --------------------------------------------
        @(posedge sys_clk);

        sref_en  = 1;
        sref_sel = 1;

        #300;

        sref_en = 0;

        wait(sref_end == 1);

        sref_sel = 0;

        // --------------------------------------------
        // LMR
        // --------------------------------------------
        @(posedge sys_clk);

        lmr_en = 1;

        wait(lmr_end == 1);

        lmr_en = 0;

        // --------------------------------------------
        // SECOND LMR
        // --------------------------------------------
        @(posedge sys_clk);

        lmr_en = 1;

        burst_len      = 3'b111;
        cas_lat        = 3'b011;
        op_mode        = 2'b00;
        wr_burst_mode  = 0;
        burst_type     = 0;

        @(posedge sys_clk);

        wait(lmr_end == 1);

        lmr_en = 0;

        // --------------------------------------------
        // WRITE BURST
        // --------------------------------------------
        @(posedge sys_clk);

        wr_en = 1;

        wait(wr_busy == 0);

        wr_data_in = 16'h0001;

        @(posedge sys_clk);

        repeat(4) begin
            wait(wr_busy == 0);
            wr_data_in = wr_data_in + 1;
            @(posedge sys_clk);
        end
        wr_wait = 1;
        @(posedge sys_clk);

        wait(wr_end);

        wr_en = 0;
        wr_wait = 0;
        @(posedge sys_clk);

        wr_en = 1;

        wait(wr_busy == 0);

        wr_data_in = 16'h0001;

        @(posedge sys_clk);

        repeat(7) begin
            wait(wr_busy == 0);
            wr_data_in = wr_data_in + 1;
            @(posedge sys_clk);
        end

        @(posedge sys_clk);

        wait(wr_end);

        wr_en = 0;

        // --------------------------------------------
        // READ BURST
        // --------------------------------------------
        @(posedge sys_clk);

        rd_en = 1;

        @(posedge sys_clk);
        #60;
        rd_wait = 1;
        wait(rd_end);
        rd_wait = 0;
        rd_en = 0;
        
        
         // --------------------------------------------
        // READ BURST
        // --------------------------------------------
        @(posedge sys_clk);

        rd_en = 1;

        @(posedge sys_clk);
        wait(rd_end);
        rd_wait = 0;
        rd_en = 0;

        // --------------------------------------------
        // END SIM
        // --------------------------------------------
        @(posedge sys_clk);
        lmr_en = 1;
        burst_len = 3'b011;                
        cas_lat   = 3'b010;            
        op_mode   = 2'b00;                   
        wr_burst_mode = 0;
        burst_type = 0; 
        @(posedge sys_clk);
        wait(lmr_end == 1);
        lmr_en = 0;
        @(posedge sys_clk);
        wr_row_in = 12'b000000000111;
        wr_column_in = 8'b00000001;
        auto_prechrg = 1'b1;
        wr_burst_len = 10'd8;               
        wr_burst_mode = 0;
        wr_dqm_in = 0;
        wr_ba_in = 2'b10;
        cmd_burst_len = 3'b010;
        burst_type = 0; 
        @(posedge sys_clk);
    // Wait until SDRAM controller completes burst write
        wr_en = 1;
        wait(wr_busy == 0);
        wr_data_in = 16'h11;
        @(posedge sys_clk);
    
        // Send remaining 7 data words
        repeat(3) begin
          wait(wr_busy == 0);
          wr_data_in = wr_data_in + 1;
          @(posedge sys_clk);
        end
        wr_wait = 1;

    // Deassert write enable after last data
        @(posedge sys_clk);
        wait(wr_end);
        wr_en = 0;
        wr_wait = 0;
        
        @(posedge sys_clk);
    // Wait until SDRAM controller completes burst write
        wr_en = 1;
        wait(wr_busy == 0);
        wr_data_in = 16'h11;
        @(posedge sys_clk);
    
        // Send remaining 7 data words
        repeat(7) begin
          wait(wr_busy == 0);
          wr_data_in = wr_data_in + 1;
          @(posedge sys_clk);
        end

    // Deassert write enable after last data
        @(posedge sys_clk);
        wait(wr_end);
        wr_en = 0;
        
        
    // --------------------------------------------
        // READ BURST
        // --------------------------------------------
        @(posedge sys_clk);

        rd_en = 1;

        @(posedge sys_clk);
        #60;
        rd_wait = 1;
        wait(rd_end);
        rd_wait = 0;
        rd_en = 0;
        
        
        @(posedge sys_clk);

        rd_en = 1;

        @(posedge sys_clk);

        wait(rd_end);

        rd_en = 0;
        #500;

        $finish;
    end

    // --------------------------------------------------
    // SDRAM Command Routing
    // --------------------------------------------------
    assign sdram_out_sel =
    {
        init_done,
        ar_en,
        sref_sel,
        lmr_en,
        wr_en,
        rd_en
    };

    always @(*) begin

        case (sdram_out_sel)

            6'b000000: begin
                sdram_cmd  = init_cmd;
                sdram_ba   = init_ba;
                sdram_addr = init_addr;
                sdram_cke  = 1'b1;
            end

            6'b110000: begin
                sdram_cmd  = ar_cmdo;
                sdram_ba   = ar_bao;
                sdram_addr = ar_addro;
                sdram_cke  = 1'b1;
            end

            6'b101000: begin
                sdram_cmd  = sref_cmdo;
                sdram_ba   = sref_bao;
                sdram_addr = sref_addro;
                sdram_cke  = sref_cke;
            end

            6'b100100: begin
                sdram_cmd  = lmr_cmdo;
                sdram_ba   = lmr_bao;
                sdram_addr = lmr_addro;
                sdram_cke  = lmr_cke;
            end

            6'b100010: begin
                sdram_cmd  = wr_cmdo;
                sdram_ba   = wr_bao;
                sdram_addr = wr_addro;
                sdram_cke  = wr_cke;
            end

            6'b100001: begin
                sdram_cmd  = rd_cmdo;
                sdram_ba   = rd_bao;
                sdram_addr = rd_addro;
                sdram_cke  = rd_cke;
            end

            default: begin
                sdram_cmd  = 4'd7;
                sdram_ba   = 2'b11;
                sdram_addr = 12'hFFF;
                sdram_cke  = 1'b1;
            end

        endcase
    end

    // --------------------------------------------------
    // SDRAM DATA BUS CONTROL
    // --------------------------------------------------

    // Controller drives SDRAM bus during WRITE
    assign sdram_data = (wr_en) ? wr_data_out : 16'bz;

    // Read controller samples SDRAM bus during READ
    assign rd_data_in = sdram_data;

    // --------------------------------------------------
    // SDRAM MODEL
    // --------------------------------------------------
    sdram_model_plus sdram_model_plus_inst (
        .Dq     (sdram_data),
        .Addr   (sdram_addr),
        .Ba     (sdram_ba),
        .Clk    (sys_clk),
        .Cke    (sdram_cke),
        .Cs_n   (sdram_cmd[3]),
        .Ras_n  (sdram_cmd[2]),
        .Cas_n  (sdram_cmd[1]),
        .We_n   (sdram_cmd[0]),
        .Dqm    (4'b0000),
        .Debug  (1'b1)
    );

endmodule