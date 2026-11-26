`define SOC2_PERI_UART_DR                  32'h20000
`define SOC2_PERI_UART_STATUS              32'h20004

`define SOC2_PERI_SD_STATUS                32'h20100
`define SOC2_PERI_SD_RD_SEC_IDX            32'h20104
`define SOC2_PERI_SD_RD_SEC_OFS            32'h20108
`define SOC2_PERI_SD_RD_DATA               32'h2010c
`define SOC2_PERI_SD_WRADDR                32'h20110
`define SOC2_PERI_SD_WRDATA                32'h20114


module peripherals (
   input          clk,
   input          uart_clk,
   input          resetn,
   input  [31:0]  rdaddress,
   output [63:0]  rdata,
   input          rden,
   input  [31:0]  wraddress,
   input  [63:0]  wdata,
   input  [7:0]   wrbyteena,
   input          wren,

   // uart
   input          uart_rx,
   output         uart_tx,
   output         uart_intr,

   input          sd_clk,
   input          sd_clk_shift180,
   input          sd_miso,
   output         sd_mosi,
   output         sd_cs_n,
   output         sd_clk_dev
   );



   //
   // UART
   //
   // level-sensitive
   //
   
   wire uart_ren;
   wire uart_wen;

   assign uart_ren = (rdaddress == `SOC2_PERI_UART_DR) & rden;
   assign uart_wen = (wraddress == `SOC2_PERI_UART_DR) & wren;

   //
   // clk 75MHz, uart_clk 25MHz
   // extend cycles 75/25 = 3
   //
   
   wire uart_wen_sync;

   cdc_sync #(
       .WIDTH(1),
       .PULSE_EXTEND(1),
       .EXTEND_CYCLES(3)
   ) u_cdc_uart_wen_stretch (
       .src_clk    (clk),
       .src_rst_n  (resetn),
       .src_sig    (uart_wen),
       .dst_clk    (uart_clk),
       .dst_rst_n  (resetn),
       .dst_sig    (uart_wen_sync)
       );


   wire [7:0] uart_dr_in;
   wire [7:0] uart_dr_q;
   wire       uart_dr_en;

   dffe_ns #(8) uart_dr_reg (
      .din   (uart_dr_in),
      .en    (uart_dr_en),
      .clk   (clk),
      .q     (uart_dr_q));
      //.se(), .si(), .so());



   wire [7:0]  tx_data;
   wire        tx_data_valid;
   wire        tx_idle;
   wire [7:0]  rx_data;
   wire        rx_data_fresh;

   assign tx_data = wdata[7:0];
   //assign tx_data_valid = uart_wen;
   assign tx_data_valid = uart_wen_sync;


   // rx_data_fresh is a one-cycle pulse on uart_clk (25 MHz). It must not be
   // used directly on clk: the clocks are asynchronous (soc2_top.sdc cuts the
   // paths between them), so a direct use can miss the pulse or go
   // metastable. Stretch it and synchronize it to clk.
   wire rx_fresh_sync;

   cdc_sync #(
       .WIDTH(1),
       .PULSE_EXTEND(1),
       .EXTEND_CYCLES(3)
   ) u_cdc_uart_rx_fresh (
       .src_clk    (uart_clk),
       .src_rst_n  (resetn),
       .src_sig    (rx_data_fresh),
       .dst_clk    (clk),
       .dst_rst_n  (resetn),
       .dst_sig    (rx_fresh_sync)
       );

   dffrle_ns #(1) uart_intr_reg (
      //.din   (rx_data_fresh & (~uart_ren)),
      .din   (rx_fresh_sync),
      .rst_l (resetn),
      .en    (rx_fresh_sync | uart_ren), // read uartdr clear the interrupt
      .clk   (clk),
      .q     (uart_intr));
      //.se(), .si(), .so());

   uart u_uart (
      .clk              (uart_clk     ),
      .rst              (~resetn      ),
      .tx_data          (tx_data      ),
      .tx_data_valid    (tx_data_valid),
      .tx_idle          (tx_idle      ),
      .txd              (uart_tx      ),
      .rx_data          (rx_data      ),
      .rx_data_fresh    (rx_data_fresh),
      .rxd              (uart_rx      )  // uty: test
      );

   // rx_data is held on uart_clk until the next byte (about 1000 clk cycles),
   // so it is stable when the synchronized pulse loads it here
   assign uart_dr_in = rx_data;
   assign uart_dr_en = rx_fresh_sync;


   wire uart_status_ren;
   wire [31:0] uart_status;

   assign uart_status_ren = (rdaddress == `SOC2_PERI_UART_STATUS) & rden;

   wire uart_tx_busy;

   // tx_idle is a level on uart_clk, used on clk: synchronize it
   wire tx_idle_sync;

   cdc_sync #(
       .WIDTH(1),
       .PULSE_EXTEND(0)
   ) u_cdc_uart_tx_idle (
       .src_clk    (uart_clk),
       .src_rst_n  (resetn),
       .src_sig    (tx_idle),
       .dst_clk    (clk),
       .dst_rst_n  (resetn),
       .dst_sig    (tx_idle_sync)
       );

   uart_tx_busy_ctrl u_uart_tx_busy_ctrl(
      .clk              (clk),
      .resetn           (resetn),
      .uart_tx_data_wen (uart_wen),
      .tx_idle          (tx_idle_sync),
      .uart_tx_busy     (uart_tx_busy)
   );

   assign uart_status = {
           31'b0,
           //tx_idle
           uart_tx_busy
           };

   //
   //  SD
   //

   wire sd_status_ren;
   wire sd_rd_sec_idx_wen;
   wire sd_rd_sec_idx_wen_q;
   wire sd_rd_sec_ofs_wen;
   wire sd_rd_data_ren;
   wire sd_wraddr_wen;
   wire sd_wrdata_wen;

   assign sd_status_ren = (rdaddress == `SOC2_PERI_SD_STATUS) & rden;
   assign sd_rd_sec_idx_wen = (wraddress == `SOC2_PERI_SD_RD_SEC_IDX) & wren;
   assign sd_rd_sec_ofs_wen = (wraddress == `SOC2_PERI_SD_RD_SEC_OFS) & wren;
   assign sd_rd_data_ren = (rdaddress == `SOC2_PERI_SD_RD_DATA) & rden;
   assign sd_wraddr_wen = (wraddress == `SOC2_PERI_SD_WRADDR) & wren;
   assign sd_wrdata_wen = (wraddress == `SOC2_PERI_SD_WRDATA) & wren;



   wire [31:0] sd_wraddr_in;
   wire [31:0] sd_wraddr_q;

   assign sd_wraddr_in = wdata[31:0];

   dffe_ns #(32) sd_wraddr_reg (
      .din   (sd_wraddr_in),
      .en    (sd_wraddr_wen),
      .clk   (clk),
      .q     (sd_wraddr_q));

   wire sd_init_end;
   wire sd_wr_busy;
   wire sd_rd_busy;
   wire sd_rd_data_en;
   wire [15:0] sd_rd_data;
   wire [15:0] sd_rdbuf_data;

   wire [31:0] sd_rd_sec_idx;
   wire [31:0] sd_rd_sec_idx_q;
   assign sd_rd_sec_idx = wraddress[2] ? wdata[63:32] : wdata[31:0];

   dffe_ns #(32) sd_rd_sec_idx_reg (
      .din   (sd_rd_sec_idx),
      .en    (sd_rd_sec_idx_wen),
      .clk   (clk),
      .q     (sd_rd_sec_idx_q));

   dff_ns #(1) sd_rd_sec_idx_wen_reg (
      .din   (sd_rd_sec_idx_wen),
      .clk   (clk),
      .q     (sd_rd_sec_idx_wen_q));

   wire [31:0] sd_rdbuf_offset_in;
   wire [31:0] sd_rdbuf_offset;

   assign sd_rdbuf_offset_in = wraddress[2] ? wdata[63:32] : wdata[31:0];

   dffe_ns #(32) sd_rdbuf_offset_reg (
      .din   (sd_rdbuf_offset_in),
      .en    (sd_rd_sec_ofs_wen),
      .clk   (clk),
      .q     (sd_rdbuf_offset));


   //
   // clk 75MHz, sd_clk 25MHz
   // extend cycles 75/25 = 3
   //
   
   wire sd_rd_sec_idx_wen_sync;

   cdc_sync #(
       .WIDTH(1),
       .PULSE_EXTEND(1),
       .EXTEND_CYCLES(3)
   ) u_cdc_sd_rd_sec_idx_wen_stretch (
       .src_clk    (clk),
       .src_rst_n  (resetn),
       .src_sig    (sd_rd_sec_idx_wen_q),
       .dst_clk    (sd_clk),
       .dst_rst_n  (resetn),
       .dst_sig    (sd_rd_sec_idx_wen_sync)
       );

//   wire [31:0] sd_rd_sec_idx_sync;
//
//   cdc_sync #(
//       .WIDTH(32),
//       .PULSE_EXTEND(1),
//       .EXTEND_CYCLES(3)
//   ) u_cdc_sd_rd_sec_idx_stretch (
//       .src_clk    (clk),
//       .src_rst_n  (resetn),
//       .src_sig    (sd_rd_sec_idx_q),
//       .dst_clk    (sd_clk),
//       .dst_rst_n  (resetn),
//       .dst_sig    (sd_rd_sec_idx_sync)
//       );


   sd_ctrl u_sd(
      .sys_clk                         (sd_clk),
      .sys_clk_shift                   (sd_clk_shift180),
      .sys_rst_n                       (resetn),

      .sd_miso                         (sd_miso),
      .sd_clk                          (sd_clk_dev),
      .sd_cs_n                         (sd_cs_n),
      .sd_mosi                         (sd_mosi),
      .wr_en                           (sd_wrdata_wen),
      .wr_addr                         (sd_wraddr_q),
      .wr_data                         (wdata[15:0]),  // uty: test  it has issue, see sd_rdbuf_idx
      .wr_busy                         (sd_wr_busy),
      .wr_req                          (),

      .rd_en                           (sd_rd_sec_idx_wen_sync), // start reading the data after writing the rd addr
      .rd_addr                         (sd_rd_sec_idx_q),
      .rd_busy                         (sd_rd_busy),
      .rd_data_en                      (sd_rd_data_en),
      .rd_data                         (sd_rd_data),

      .init_end                        (sd_init_end)
   );


   sd_rdbuf u_sd_rdbuf(
      .clk                             (clk),
      .sd_clk                          (sd_clk),
      .resetn                          (resetn),

      .cnt_reset                       (sd_rd_sec_idx_wen_sync),
      //.cnt_reset                       (~sd_rd_busy),
      .rd_data_vld                     (sd_rd_data_en),
      .rd_data                         (sd_rd_data),

      .buf_offset                      (sd_rdbuf_offset[8:1]), // index for 16-bit word
      .buf_data                        (sd_rdbuf_data)
   );

   //
   // consist with ram, return data in the next cycle
   // sd_rdbuf_data read latency is 1 cyle
   //

   wire [31:0] rdata32_part_in; 
   wire [31:0] rdata32_part_q; 

   assign rdata32_part_in = {32{uart_ren}} & {24'h0, uart_dr_q} |
                            {32{uart_status_ren}} & uart_status |
                            {32{sd_status_ren}} & {29'h0, sd_wr_busy, sd_rd_busy, sd_init_end};

   dff_ns #(32) rdata32_part_reg (
      .din   (rdata32_part_in),
      .clk   (clk),
      .q     (rdata32_part_q));


   wire sd_rd_data_ren_dly;
   dff_ns #(1) sd_rd_data_ren_reg (
      .din   (sd_rd_data_ren),
      .clk   (clk),
      .q     (sd_rd_data_ren_dly));

   wire [31:0] rdata32;

   wire addr_high;
   dff_ns #(1) addr_high_reg (
      .din   (rdaddress[2]),
      .clk   (clk),
      .q     (addr_high));

   assign rdata32 = rdata32_part_q | {{32{sd_rd_data_ren_dly}} & sd_rdbuf_data};
   assign rdata = addr_high ? {rdata32, 32'b0} : {32'b0, rdata32};

endmodule


