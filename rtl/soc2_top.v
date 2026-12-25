`include "../../rtl/cpu7b/rtl/defines.vh"

module soc2_top(
   input              clk,
   input              resetn,

   output [2:0]       vga_rgb,
   output             vga_hsync,
   output             vga_vsync,
   input              uart_rx,
   output             uart_tx,

   output             sdram0_clk,
   inout  [15:0]      sdram0_dq,
   output [12:0]      sdram0_addr,
   output [ 1:0]      sdram0_ba,
   output             sdram0_cas_n,
   output             sdram0_ras_n,
   output             sdram0_we_n,
   output             sdram0_cs_n,
   output             sdram0_cke,
   output [ 1:0]      sdram0_dqm,

   output             sdram1_clk,
   inout  [15:0]      sdram1_dq,
   output [12:0]      sdram1_addr,
   output [ 1:0]      sdram1_ba,
   output             sdram1_cas_n,
   output             sdram1_ras_n,
   output             sdram1_we_n,
   output             sdram1_cs_n,
   output             sdram1_cke,
   output [ 1:0]      sdram1_dqm,

   output             sd_clk_dev,
   input              sd_miso,
   output             sd_mosi,
   output             sd_cs_n
   );

localparam AVALON_ADDR_WIDTH = 24;
localparam AVALON_DATA_WIDTH = 16;

   wire pll_clk_out_75mhz;
   wire pll_clk_out_75mhz_shift;
   wire pll_clk_out_50mhz_shift;
   wire pll_clk_out_25mhz;
   wire pll_clk_out_25mhz_shift180;
   wire pll_locked;

//   wire pll_locked_resetn;


   pll u_pll(
//      .areset      (!resetn),
      .inclk0      (clk),
      .c0          (pll_clk_out_25mhz),
      .c1          (pll_clk_out_75mhz),
      .c2          (pll_clk_out_25mhz_shift180),
      .c3          (pll_clk_out_75mhz_shift),
      .c4          (pll_clk_out_50mhz_shift),
      .locked      (pll_locked)
      );

   wire sys_clk;
   wire vga_clk;
   wire uart_clk;
   wire sd_clk;
   wire sd_clk_shift180;

   assign sys_clk = clk; // 50mhz
   //assign sys_clk = pll_clk_out_75mhz;
   //assign sys_clk = pll_clk_out_25mhz;

//   assign sdram_clk = sys_clk;
   //assign sdram0_clk = pll_clk_out_75mhz_shift;
   //assign sdram1_clk = pll_clk_out_75mhz_shift;
   assign sdram0_clk = pll_clk_out_50mhz_shift;
   assign sdram1_clk = pll_clk_out_50mhz_shift;

   assign vga_clk = pll_clk_out_25mhz;
   assign uart_clk = pll_clk_out_25mhz;
   assign sd_clk = pll_clk_out_25mhz;
   assign sd_clk_shift180 = pll_clk_out_25mhz_shift180;


//   assign pll_locked_resetn = pll_locked & resetn;
   
   wire [3:0]         cpu_arid;
   wire [31:0]        cpu_araddr;
   wire [7:0]         cpu_arlen;
   wire [2:0]         cpu_arsize;
   wire [1:0]         cpu_arburst;
   wire               cpu_arlock;
   wire [3:0]         cpu_arcache;
   wire [2:0]         cpu_arprot;
   wire               cpu_arvalid;
   wire               cpu_arready;
                      
   wire [3:0]         cpu_rid;
   wire [63:0]        cpu_rdata;
   wire [1:0]         cpu_rresp;
   wire               cpu_rlast;
   wire               cpu_rvalid;
   wire               cpu_rready;
                      
   wire [3:0]         cpu_awid;
   wire [31:0]        cpu_awaddr;
   wire [7:0]         cpu_awlen;
   wire [2:0]         cpu_awsize;
   wire [1:0]         cpu_awburst;
   wire               cpu_awlock;
   wire [3:0]         cpu_awcache;
   wire [2:0]         cpu_awprot;
   wire               cpu_awvalid;
   wire               cpu_awready;
   wire [3:0]         cpu_wid;
   wire [63:0]        cpu_wdata;
   wire [7:0]         cpu_wstrb;
   wire               cpu_wlast;
   wire               cpu_wvalid;
   wire               cpu_wready;
                      
   wire [3:0]         cpu_bid;
   wire [1:0]         cpu_bresp;
   wire               cpu_bvalid;
   wire               cpu_bready;
   

   wire [3:0]         dma_arid;
   wire [31:0]        dma_araddr;
   wire [7:0]         dma_arlen;
   wire [2:0]         dma_arsize;
   wire [1:0]         dma_arburst;
   wire               dma_arlock;
   //wire [3:0]         dma_arcache;
   //wire [2:0]         dma_arprot;
   wire               dma_arvalid;
   wire               dma_arready;
                      
   wire [3:0]         dma_rid;
   wire [63:0]        dma_rdata;
   wire [1:0]         dma_rresp;
   wire               dma_rlast;
   wire               dma_rvalid;
   wire               dma_rready;
                      
   wire [3:0]         dma_awid;
   wire [31:0]        dma_awaddr;
   wire [7:0]         dma_awlen;
   wire [2:0]         dma_awsize;
   wire [1:0]         dma_awburst;
   wire               dma_awlock;
   //wire [3:0]         dma_awcache;
   //wire [2:0]         dma_awprot;
   wire               dma_awvalid;
   wire               dma_awready;
   wire [3:0]         dma_wid;
   wire [63:0]        dma_wdata;
   wire [7:0]         dma_wstrb;
   wire               dma_wlast;
   wire               dma_wvalid;
   wire               dma_wready;
                      
   wire [3:0]         dma_bid;
   wire [1:0]         dma_bresp;
   wire               dma_bvalid;
   wire               dma_bready;

   wire [3:0]         s0_arid;
   wire [31:0]        s0_araddr;
   wire [7:0]         s0_arlen;
   wire [2:0]         s0_arsize;
   wire [1:0]         s0_arburst;
   wire               s0_arlock;
   wire [3:0]         s0_arcache;
   wire [2:0]         s0_arprot;
   wire               s0_arvalid;
   wire               s0_arready;
                      
   wire [3:0]         s0_rid;
   wire [63:0]        s0_rdata;
   wire [1:0]         s0_rresp;
   wire               s0_rlast;
   wire               s0_rvalid;
   wire               s0_rready;
                      
   wire [3:0]         s0_awid;
   wire [31:0]        s0_awaddr;
   wire [7:0]         s0_awlen;
   wire [2:0]         s0_awsize;
   wire [1:0]         s0_awburst;
   wire               s0_awlock;
   wire [3:0]         s0_awcache;
   wire [2:0]         s0_awprot;
   wire               s0_awvalid;
   wire               s0_awready;
   wire [3:0]         s0_wid;
   wire [63:0]        s0_wdata;
   wire [7:0]         s0_wstrb;
   wire               s0_wlast;
   wire               s0_wvalid;
   wire               s0_wready;
                      
   wire [3:0]         s0_bid;
   wire [1:0]         s0_bresp;
   wire               s0_bvalid;
   wire               s0_bready;



   wire [3:0]         s1_arid;
   wire [31:0]        s1_araddr;
   wire [7:0]         s1_arlen;
   wire [2:0]         s1_arsize;
   wire [1:0]         s1_arburst;
   wire               s1_arlock;
   wire [3:0]         s1_arcache;
   wire [2:0]         s1_arprot;
   wire               s1_arvalid;
   wire               s1_arready;
                      
   wire [3:0]         s1_rid;
   wire [63:0]        s1_rdata;
   wire [1:0]         s1_rresp;
   wire               s1_rlast;
   wire               s1_rvalid;
   wire               s1_rready;
                      
   wire [3:0]         s1_awid;
   wire [31:0]        s1_awaddr;
   wire [7:0]         s1_awlen;
   wire [2:0]         s1_awsize;
   wire [1:0]         s1_awburst;
   wire               s1_awlock;
   wire [3:0]         s1_awcache;
   wire [2:0]         s1_awprot;
   wire               s1_awvalid;
   wire               s1_awready;
   wire [3:0]         s1_wid;
   wire [63:0]        s1_wdata;
   wire [7:0]         s1_wstrb;
   wire               s1_wlast;
   wire               s1_wvalid;
   wire               s1_wready;
                      
   wire [3:0]         s1_bid;
   wire [1:0]         s1_bresp;
   wire               s1_bvalid;
   wire               s1_bready;

   wire [3:0]         s2_arid;
   wire [31:0]        s2_araddr;
   wire [7:0]         s2_arlen;
   wire [2:0]         s2_arsize;
   wire [1:0]         s2_arburst;
   wire               s2_arlock;
   wire [3:0]         s2_arcache;
   wire [2:0]         s2_arprot;
   wire               s2_arvalid;
   wire               s2_arready;
                      
   wire [3:0]         s2_rid;
   wire [63:0]        s2_rdata;
   wire [1:0]         s2_rresp;
   wire               s2_rlast;
   wire               s2_rvalid;
   wire               s2_rready;
                      
   wire [3:0]         s2_awid;
   wire [31:0]        s2_awaddr;
   wire [7:0]         s2_awlen;
   wire [2:0]         s2_awsize;
   wire [1:0]         s2_awburst;
   wire               s2_awlock;
   wire [3:0]         s2_awcache;
   wire [2:0]         s2_awprot;
   wire               s2_awvalid;
   wire               s2_awready;
   wire [3:0]         s2_wid;
   wire [63:0]        s2_wdata;
   wire [7:0]         s2_wstrb;
   wire               s2_wlast;
   wire               s2_wvalid;
   wire               s2_wready;
                      
   wire [3:0]         s2_bid;
   wire [1:0]         s2_bresp;
   wire               s2_bvalid;
   wire               s2_bready;

   wire [3:0]         s3_arid;
   wire [31:0]        s3_araddr;
   wire [7:0]         s3_arlen;
   wire [2:0]         s3_arsize;
   wire [1:0]         s3_arburst;
   wire               s3_arlock;
   wire [3:0]         s3_arcache;
   wire [2:0]         s3_arprot;
   wire               s3_arvalid;
   wire               s3_arready;
                      
   wire [3:0]         s3_rid;
   wire [63:0]        s3_rdata;
   wire [1:0]         s3_rresp;
   wire               s3_rlast;
   wire               s3_rvalid;
   wire               s3_rready;
                      
   wire [3:0]         s3_awid;
   wire [31:0]        s3_awaddr;
   wire [7:0]         s3_awlen;
   wire [2:0]         s3_awsize;
   wire [1:0]         s3_awburst;
   wire               s3_awlock;
   wire [3:0]         s3_awcache;
   wire [2:0]         s3_awprot;
   wire               s3_awvalid;
   wire               s3_awready;
   wire [3:0]         s3_wid;
   wire [63:0]        s3_wdata;
   wire [7:0]         s3_wstrb;
   wire               s3_wlast;
   wire               s3_wvalid;
   wire               s3_wready;
                      
   wire [3:0]         s3_bid;
   wire [1:0]         s3_bresp;
   wire               s3_bvalid;
   wire               s3_bready;

   wire [3:0]         s4_arid;
   wire [31:0]        s4_araddr;
   wire [7:0]         s4_arlen;
   wire [2:0]         s4_arsize;
   wire [1:0]         s4_arburst;
   wire               s4_arlock;
   wire [3:0]         s4_arcache;
   wire [2:0]         s4_arprot;
   wire               s4_arvalid;
   wire               s4_arready;
                      
   wire [3:0]         s4_rid;
   wire [63:0]        s4_rdata;
   wire [1:0]         s4_rresp;
   wire               s4_rlast;
   wire               s4_rvalid;
   wire               s4_rready;
                      
   wire [3:0]         s4_awid;
   wire [31:0]        s4_awaddr;
   wire [7:0]         s4_awlen;
   wire [2:0]         s4_awsize;
   wire [1:0]         s4_awburst;
   wire               s4_awlock;
   wire [3:0]         s4_awcache;
   wire [2:0]         s4_awprot;
   wire               s4_awvalid;
   wire               s4_awready;
   wire [3:0]         s4_wid;
   wire [63:0]        s4_wdata;
   wire [7:0]         s4_wstrb;
   wire               s4_wlast;
   wire               s4_wvalid;
   wire               s4_wready;
                      
   wire [3:0]         s4_bid;
   wire [1:0]         s4_bresp;
   wire               s4_bvalid;
   wire               s4_bready;

   wire [3:0]         s5_arid;
   wire [31:0]        s5_araddr;
   wire [7:0]         s5_arlen;
   wire [2:0]         s5_arsize;
   wire [1:0]         s5_arburst;
   wire               s5_arlock;
   wire [3:0]         s5_arcache;
   wire [2:0]         s5_arprot;
   wire               s5_arvalid;
   wire               s5_arready;
                      
   wire [3:0]         s5_rid;
   wire [63:0]        s5_rdata;
   wire [1:0]         s5_rresp;
   wire               s5_rlast;
   wire               s5_rvalid;
   wire               s5_rready;
                      
   wire [3:0]         s5_awid;
   wire [31:0]        s5_awaddr;
   wire [7:0]         s5_awlen;
   wire [2:0]         s5_awsize;
   wire [1:0]         s5_awburst;
   wire               s5_awlock;
   wire [3:0]         s5_awcache;
   wire [2:0]         s5_awprot;
   wire               s5_awvalid;
   wire               s5_awready;
   wire [3:0]         s5_wid;
   wire [63:0]        s5_wdata;
   wire [7:0]         s5_wstrb;
   wire               s5_wlast;
   wire               s5_wvalid;
   wire               s5_wready;
                      
   wire [3:0]         s5_bid;
   wire [1:0]         s5_bresp;
   wire               s5_bvalid;
   wire               s5_bready;

   //ram
   wire [`ADDR_WIDTH-1:0]    ram_raddr;
   wire [`DATA_WIDTH-1:0]    ram_rdata;
   wire                      ram_ren  ;
   wire [`ADDR_WIDTH-1:0]    ram_waddr;
   wire [`DATA_WIDTH-1:0]    ram_wdata;
   wire [`DATA_WIDTH/8-1:0]  ram_wen;


   //vga ram
   wire [`ADDR_WIDTH-1:0]    vga_raddr;
   wire [`DATA_WIDTH-1:0]    vga_rdata;
   wire                      vga_ren  ;
   wire [`ADDR_WIDTH-1:0]    vga_waddr;
   wire [`DATA_WIDTH-1:0]    vga_wdata;
   wire [`DATA_WIDTH/8-1:0]  vga_wen;
  
   // peripherals 
   wire [`ADDR_WIDTH-1:0]    peri_raddr;
   wire [`DATA_WIDTH-1:0]    peri_rdata;
   wire                      peri_ren  ;
   wire [`ADDR_WIDTH-1:0]    peri_waddr;
   wire [`DATA_WIDTH-1:0]    peri_wdata;
   wire [`DATA_WIDTH/8-1:0]  peri_wen;

   // sdram controller
   wire [AVALON_ADDR_WIDTH-1:0]    av0_address;
   wire                            av0_write;
   wire                            av0_read;
   wire [AVALON_DATA_WIDTH-1:0]    av0_writedata;
   wire [1:0]                      av0_byteenable;
   wire                            av0_burstcount;
   wire [AVALON_DATA_WIDTH-1:0]    av0_readdata;
   wire                            av0_waitrequest;
   wire                            av0_readdatavalid;

   wire [AVALON_ADDR_WIDTH-1:0]    av1_address;
   wire                            av1_write;
   wire                            av1_read;
   wire [AVALON_DATA_WIDTH-1:0]    av1_writedata;
   wire [1:0]                      av1_byteenable;
   wire                            av1_burstcount;
   wire [AVALON_DATA_WIDTH-1:0]    av1_readdata;
   wire                            av1_waitrequest;
   wire                            av1_readdatavalid;


   assign dma_arid = 'h0;
   assign dma_araddr = 'h0;    
   assign dma_arlen = 'h0;
   assign dma_arsize = 'h0;
   assign dma_arburst = 'h0;
   assign dma_arlock = 'h0;
   //assign dma_arcache = 'h0;
   //assign dma_arprot = 'h0;
   assign dma_arvalid = 'h0;
   assign dma_arready = 'h0;

   assign dma_rid = 'h0;
   assign dma_rdata = 'h0;
   assign dma_rresp = 'h0;
   assign dma_rlast = 'h0;
   assign dma_rvalid = 'h0;
   assign dma_rready = 'h0;

   assign dma_awid = 'h0;
   assign dma_awaddr = 'h0;
   assign dma_awlen = 'h0;
   assign dma_awsize = 'h0;
   assign dma_awburst = 'h0;
   assign dma_awlock = 'h0;
   //assign dma_awcache = 'h0;
   //assign dma_awprot = 'h0;
   assign dma_awvalid = 'h0;
   assign dma_awready = 'h0;
   assign dma_wid = 'h0;
   assign dma_wdata = 'h0;
   assign dma_wstrb = 'h0;
   assign dma_wlast = 'h0;
   assign dma_wvalid = 'h0;
   assign dma_wready = 'h0;

   assign dma_bid = 'h0;
   assign dma_bresp = 'h0;
   assign dma_bvalid = 'h0;
   assign dma_bready = 'h0;


   wire ext_intr;
   //reg ext_intr;

   c7b u_c7b(
      .clk          (sys_clk           ),
      .resetn       (resetn            ),
      
      .ext_intr     (ext_intr          ),

      .awid         (cpu_awid          ),           
      .awaddr       (cpu_awaddr        ),
      .awlen        (cpu_awlen         ),
      .awsize       (cpu_awsize        ),
      .awburst      (cpu_awburst       ),
      .awlock       (cpu_awlock        ),
      .awcache      (cpu_awcache       ),
      .awprot       (cpu_awprot        ),
      .awvalid      (cpu_awvalid       ),
      .awready      (cpu_awready       ),
      .wid          (cpu_wid           ),
      .wdata        (cpu_wdata         ),
      .wstrb        (cpu_wstrb         ),
      .wlast        (cpu_wlast         ),
      .wvalid       (cpu_wvalid        ),
      .wready       (cpu_wready        ),
      .bid          (cpu_bid           ),
      .bresp        (cpu_bresp         ),
      .bvalid       (cpu_bvalid        ),
      .bready       (cpu_bready        ),

      .arid         (cpu_arid          ),
      .araddr       (cpu_araddr        ),
      .arlen        (cpu_arlen         ),
      .arsize       (cpu_arsize        ),
      .arburst      (cpu_arburst       ),
      .arlock       (cpu_arlock        ),
      .arcache      (cpu_arcache       ),
      .arprot       (cpu_arprot        ),
      .arvalid      (cpu_arvalid       ),
      .arready      (cpu_arready       ),

      .rid          (cpu_rid           ),
      .rdata        (cpu_rdata         ),
      .rresp        (cpu_rresp         ),
      .rlast        (cpu_rlast         ),
      .rvalid       (cpu_rvalid        ),
      .rready       (cpu_rready        )
   );


   assign cpu_rid[3] = 1'b0;
   assign cpu_bid[3] = 1'b0;


   amba_axi_m2s6 #(
      .WIDTH_CID    (1), // two masters need 1 bit to distinguish 
      .WIDTH_ID     (3),
      .SLAVE_EN0    (1),
      .ADDR_BASE0   ('h1c000000),
      .ADDR_LENGTH0 (16),
      .SLAVE_EN1    (1),
      .ADDR_BASE1   ('h10000),
      .ADDR_LENGTH1 (11),
      .SLAVE_EN2    (1),
      .ADDR_BASE2   ('h20000),
      .ADDR_LENGTH2 (16),      // 64KB
      .SLAVE_EN3    (1),
      .ADDR_BASE3   ('h2000000),
      .ADDR_LENGTH3 (25),      // 32MB
      .SLAVE_EN4    (1),
      .ADDR_BASE4   ('h4000000),
      .ADDR_LENGTH4 (25),      // 32MB
      .SLAVE_EN5    (0),       // slave5 is not enabled
      .ADDR_BASE5   ('h0),
      .ADDR_LENGTH5 (0) 
   )

   u_amba_axi_m2s6 (
      .ARESETn      (resetn            ),
      .ACLK         (sys_clk           ), 

      .M0_MID       (1'b0                ),
      .M0_AWID      (cpu_awid[2:0]           ),
      .M0_AWADDR    (cpu_awaddr         ),
      .M0_AWLEN     (cpu_awlen          ),
      .M0_AWLOCK    (cpu_awlock         ),
      .M0_AWSIZE    (cpu_awsize         ),
      .M0_AWBURST   (cpu_awburst        ),
      `ifdef  AMBA_AXI_CACHE
      .M0_AWCACHE   (cpu_awcache        ),
      `endif
      `ifdef AMBA_AXI_PROT
      .M0_AWPROT    (cpu_awprot         ),
      `endif
      .M0_AWVALID   (cpu_awvalid        ),
      .M0_AWREADY   (cpu_awready        ),
      `ifdef AMBA_QOS
      .M0_AWQOS     (cpu_awqos          ),
      .M0_AWREGION  (cpu_awregion       ),
      `endif
      `ifdef AMBA_AXI_AWUSER
      .M0_AWUSER    (cpu_awuser         ),
      `endif
      .M0_WID       (cpu_wid[2:0]            ),
      .M0_WDATA     (cpu_wdata          ),
      .M0_WSTRB     (cpu_wstrb          ),
      .M0_WLAST     (cpu_wlast          ),
      .M0_WVALID    (cpu_wvalid         ),
      .M0_WREADY    (cpu_wready         ),
      `ifdef AMBA_AXI_WUSER
      .M0_WUSER     (cpu_wuser          ),
      `endif
      .M0_BID       (cpu_bid[2:0]            ),
      .M0_BRESP     (cpu_bresp          ),
      .M0_BVALID    (cpu_bvalid         ),
      .M0_BREADY    (cpu_bready         ),
      `ifdef AMBA_AXI_BUSER
      .M0_BUSER     (cpu_buser          ),
      `endif
      .M0_ARID      (cpu_arid[2:0]           ),
      .M0_ARADDR    (cpu_araddr         ),
      .M0_ARLEN     (cpu_arlen          ),
      .M0_ARLOCK    (cpu_arlock         ),
      .M0_ARSIZE    (cpu_arsize         ),
      .M0_ARBURST   (cpu_arburst        ),
      `ifdef  AMBA_AXI_CACHE
      .M0_ARCACHE   (cpu_arcache        ),
      `endif
      `ifdef AMBA_AXI_PROT
      .M0_ARPROT    (cpu_arprot         ),
      `endif
      .M0_ARVALID   (cpu_arvalid        ),
      .M0_ARREADY   (cpu_arready        ),
      `ifdef AMBA_QOS
      .M0_ARQOS     (cpu_arqos          ),
      .M0_ARREGION  (cpu_arregion       ),
      `endif
      `ifdef AMBA_AXI_ARUSER
      .M0_ARUSER    (cpu_aruser         ),
      `endif
      .M0_RID       (cpu_rid[2:0]            ),
      .M0_RDATA     (cpu_rdata          ),
      .M0_RRESP     (cpu_rresp          ),
      .M0_RLAST     (cpu_rlast          ),
      .M0_RVALID    (cpu_rvalid         ),
      .M0_RREADY    (cpu_rready         ),
      `ifdef AMBA_AXI_RUSER
      .M0_RUSER     (cpu_ruser          ),
      `endif


      .M1_MID       (1'b1               ),
      .M1_AWID      (dma_awid[2:0]           ),
      .M1_AWADDR    (dma_awaddr         ),
      .M1_AWLEN     (dma_awlen          ),
      .M1_AWLOCK    (dma_awlock         ),
      .M1_AWSIZE    (dma_awsize         ),
      .M1_AWBURST   (dma_awburst        ),
      `ifdef  AMBA_AXI_CACHE
      .M1_AWCACHE   (dma_awcache        ),
      `endif
      `ifdef AMBA_AXI_PROT
      .M1_AWPROT    (dma_awprot         ),
      `endif
      .M1_AWVALID   (dma_awvalid        ),
      .M1_AWREADY   (dma_awready        ),
      `ifdef AMBA_QOS
      .M1_AWQOS     (dma_awqos          ),
      .M1_AWREGION  (dma_awregion       ),
      `endif
      `ifdef AMBA_AXI_AWUSER
      .M1_AWUSER    (dma_awuser         ),
      `endif
      .M1_WID       (dma_wid[2:0]            ),
      .M1_WDATA     (dma_wdata          ),
      .M1_WSTRB     (dma_wstrb          ),
      .M1_WLAST     (dma_wlast          ),
      .M1_WVALID    (dma_wvalid         ),
      .M1_WREADY    (dma_wready         ),
      `ifdef AMBA_AXI_WUSER
      .M1_WUSER     (dma_wuser          ),
      `endif
      .M1_BID       (dma_bid[2:0]            ),
      .M1_BRESP     (dma_bresp          ),
      .M1_BVALID    (dma_bvalid         ),
      .M1_BREADY    (dma_bready         ),
      `ifdef AMBA_AXI_BUSER
      .M1_BUSER     (dma_buser          ),
      `endif
      .M1_ARID      (dma_arid[2:0]           ),
      .M1_ARADDR    (dma_araddr         ),
      .M1_ARLEN     (dma_arlen          ),
      .M1_ARLOCK    (dma_arlock         ),
      .M1_ARSIZE    (dma_arsize         ),
      .M1_ARBURST   (dma_arburst        ),
      `ifdef  AMBA_AXI_CACHE
      .M1_ARCACHE   (dma_arcache        ),
      `endif
      `ifdef AMBA_AXI_PROT
      .M1_ARPROT    (dma_arprot         ),
      `endif
      .M1_ARVALID   (dma_arvalid        ),
      .M1_ARREADY   (dma_arready        ),
      `ifdef AMBA_QOS
      .M1_ARQOS     (dma_arqos          ),
      .M1_ARREGION  (dma_arregion       ),
      `endif
      `ifdef AMBA_AXI_ARUSER
      .M1_ARUSER    (dma_aruser         ),
      `endif
      .M1_RID       (dma_rid[2:0]            ),
      .M1_RDATA     (dma_rdata          ),
      .M1_RRESP     (dma_rresp          ),
      .M1_RLAST     (dma_rlast          ),
      .M1_RVALID    (dma_rvalid         ),
      .M1_RREADY    (dma_rready         ),
      `ifdef AMBA_AXI_RUSER
      .M1_RUSER     (dma_ruser          ),
      `endif


      .S0_AWID      (s0_awid           ),
      .S0_AWADDR    (s0_awaddr         ),
      .S0_AWLEN     (s0_awlen          ),
      .S0_AWLOCK    (s0_awlock         ),
      .S0_AWSIZE    (s0_awsize         ),
      .S0_AWBURST   (s0_awburst        ),
      `ifdef  AMBA_AXI_CACHE
      .S0_AWCACHE   (s0_awcache        ),
      `endif
      `ifdef AMBA_AXI_PROT
      .S0_AWPROT    (s0_awprot         ),
      `endif
      .S0_AWVALID   (s0_awvalid        ),
      .S0_AWREADY   (s0_awready        ),
      `ifdef AMBA_QOS
      .S0_AWQOS     (s0_awqos          ),
      .S0_AWREGION  (s0_awregion       ),
      `endif
      `ifdef AMBA_AXI_AWUSER
      .S0_AWUSER    (s0_awuser         ),
      `endif
      .S0_WID       (s0_wid            ),
      .S0_WDATA     (s0_wdata          ),
      .S0_WSTRB     (s0_wstrb          ),
      .S0_WLAST     (s0_wlast          ),
      .S0_WVALID    (s0_wvalid         ),
      .S0_WREADY    (s0_wready         ),
      `ifdef AMBA_AXI_WUSER
      .S0_WUSER     (s0_wuser          ),
      `endif
      .S0_BID       (s0_bid            ),
      .S0_BRESP     (s0_bresp          ),
      .S0_BVALID    (s0_bvalid         ),
      .S0_BREADY    (s0_bready         ),
      `ifdef AMBA_AXI_BUSER
      .S0_BUSER     (s0_buser          ),
      `endif
      .S0_ARID      (s0_arid           ),
      .S0_ARADDR    (s0_araddr         ),
      .S0_ARLEN     (s0_arlen          ),
      .S0_ARLOCK    (s0_arlock         ),
      .S0_ARSIZE    (s0_arsize         ),
      .S0_ARBURST   (s0_arburst        ),
      `ifdef  AMBA_AXI_CACHE
      .S0_ARCACHE   (s0_arcache        ),
      `endif
      `ifdef AMBA_AXI_PROT
      .S0_ARPROT    (s0_arprot         ),
      `endif
      .S0_ARVALID   (s0_arvalid        ),
      .S0_ARREADY   (s0_arready        ),
      `ifdef AMBA_QOS
      .S0_ARQOS     (s0_arqos          ),
      .S0_ARREGION  (s0_arregion       ),
      `endif
      `ifdef AMBA_AXI_ARUSER
      .S0_ARUSER    (s0_aruser         ),
      `endif
      .S0_RID       (s0_rid            ),
      .S0_RDATA     (s0_rdata          ),
      .S0_RRESP     (s0_rresp          ),
      .S0_RLAST     (s0_rlast          ),
      .S0_RVALID    (s0_rvalid         ),
      .S0_RREADY    (s0_rready         ),
      `ifdef AMBA_AXI_RUSER
      .S0_RUSER     (s0_ruser          ),
      `endif


      .S1_AWID      (s1_awid           ),
      .S1_AWADDR    (s1_awaddr         ),
      .S1_AWLEN     (s1_awlen          ),
      .S1_AWLOCK    (s1_awlock         ),
      .S1_AWSIZE    (s1_awsize         ),
      .S1_AWBURST   (s1_awburst        ),
      `ifdef  AMBA_AXI_CACHE
      .S1_AWCACHE   (s1_awcache        ),
      `endif
      `ifdef AMBA_AXI_PROT
      .S1_AWPROT    (s1_awprot         ),
      `endif
      .S1_AWVALID   (s1_awvalid        ),
      .S1_AWREADY   (s1_awready        ),
      `ifdef AMBA_QOS
      .S1_AWQOS     (s1_awqos          ),
      .S1_AWREGION  (s1_awregion       ),
      `endif
      `ifdef AMBA_AXI_AWUSER
      .S1_AWUSER    (s1_awuser         ),
      `endif
      .S1_WID       (s1_wid            ),
      .S1_WDATA     (s1_wdata          ),
      .S1_WSTRB     (s1_wstrb          ),
      .S1_WLAST     (s1_wlast          ),
      .S1_WVALID    (s1_wvalid         ),
      .S1_WREADY    (s1_wready         ),
      `ifdef AMBA_AXI_WUSER
      .S1_WUSER     (s1_wuser          ),
      `endif
      .S1_BID       (s1_bid            ),
      .S1_BRESP     (s1_bresp          ),
      .S1_BVALID    (s1_bvalid         ),
      .S1_BREADY    (s1_bready         ),
      `ifdef AMBA_AXI_BUSER
      .S1_BUSER     (s1_buser          ),
      `endif
      .S1_ARID      (s1_arid           ),
      .S1_ARADDR    (s1_araddr         ),
      .S1_ARLEN     (s1_arlen          ),
      .S1_ARLOCK    (s1_arlock         ),
      .S1_ARSIZE    (s1_arsize         ),
      .S1_ARBURST   (s1_arburst        ),
      `ifdef  AMBA_AXI_CACHE
      .S1_ARCACHE   (s1_arcache        ),
      `endif
      `ifdef AMBA_AXI_PROT
      .S1_ARPROT    (s1_arprot         ),
      `endif
      .S1_ARVALID   (s1_arvalid        ),
      .S1_ARREADY   (s1_arready        ),
      `ifdef AMBA_QOS
      .S1_ARQOS     (s1_arqos          ),
      .S1_ARREGION  (s1_arregion       ),
      `endif
      `ifdef AMBA_AXI_ARUSER
      .S1_ARUSER    (s1_aruser         ),
      `endif
      .S1_RID       (s1_rid            ),
      .S1_RDATA     (s1_rdata          ),
      .S1_RRESP     (s1_rresp          ),
      .S1_RLAST     (s1_rlast          ),
      .S1_RVALID    (s1_rvalid         ),
      .S1_RREADY    (s1_rready         ),
      `ifdef AMBA_AXI_RUSER
      .S1_RUSER     (s1_ruser          ),
      `endif

      .S2_AWID      (s2_awid           ),
      .S2_AWADDR    (s2_awaddr         ),
      .S2_AWLEN     (s2_awlen          ),
      .S2_AWLOCK    (s2_awlock         ),
      .S2_AWSIZE    (s2_awsize         ),
      .S2_AWBURST   (s2_awburst        ),
      `ifdef  AMBA_AXI_CACHE
      .S2_AWCACHE   (s2_awcache        ),
      `endif
      `ifdef AMBA_AXI_PROT
      .S2_AWPROT    (s2_awprot         ),
      `endif
      .S2_AWVALID   (s2_awvalid        ),
      .S2_AWREADY   (s2_awready        ),
      `ifdef AMBA_QOS
      .S2_AWQOS     (s2_awqos          ),
      .S2_AWREGION  (s2_awregion       ),
      `endif
      `ifdef AMBA_AXI_AWUSER
      .S2_AWUSER    (s2_awuser         ),
      `endif
      .S2_WID       (s2_wid            ),
      .S2_WDATA     (s2_wdata          ),
      .S2_WSTRB     (s2_wstrb          ),
      .S2_WLAST     (s2_wlast          ),
      .S2_WVALID    (s2_wvalid         ),
      .S2_WREADY    (s2_wready         ),
      `ifdef AMBA_AXI_WUSER
      .S2_WUSER     (s2_wuser          ),
      `endif
      .S2_BID       (s2_bid            ),
      .S2_BRESP     (s2_bresp          ),
      .S2_BVALID    (s2_bvalid         ),
      .S2_BREADY    (s2_bready         ),
      `ifdef AMBA_AXI_BUSER
      .S2_BUSER     (s2_buser          ),
      `endif
      .S2_ARID      (s2_arid           ),
      .S2_ARADDR    (s2_araddr         ),
      .S2_ARLEN     (s2_arlen          ),
      .S2_ARLOCK    (s2_arlock         ),
      .S2_ARSIZE    (s2_arsize         ),
      .S2_ARBURST   (s2_arburst        ),
      `ifdef  AMBA_AXI_CACHE
      .S2_ARCACHE   (s2_arcache        ),
      `endif
      `ifdef AMBA_AXI_PROT
      .S2_ARPROT    (s2_arprot         ),
      `endif
      .S2_ARVALID   (s2_arvalid        ),
      .S2_ARREADY   (s2_arready        ),
      `ifdef AMBA_QOS
      .S2_ARQOS     (s2_arqos          ),
      .S2_ARREGION  (s2_arregion       ),
      `endif
      `ifdef AMBA_AXI_ARUSER
      .S2_ARUSER    (s2_aruser         ),
      `endif
      .S2_RID       (s2_rid            ),
      .S2_RDATA     (s2_rdata          ),
      .S2_RRESP     (s2_rresp          ),
      .S2_RLAST     (s2_rlast          ),
      .S2_RVALID    (s2_rvalid         ),
      .S2_RREADY    (s2_rready         ),
      `ifdef AMBA_AXI_RUSER
      .S2_RUSER     (s2_ruser          ),
      `endif

      .S3_AWID      (s3_awid),
      .S3_AWADDR    (s3_awaddr),
      .S3_AWLEN     (s3_awlen),
      .S3_AWLOCK    (s3_awlock),
      .S3_AWSIZE    (s3_awsize),
      .S3_AWBURST   (s3_awburst),
      `ifdef  AMBA_AXI_CACHE
      .S3_AWCACHE   (s3_awcache),
      `endif
      `ifdef AMBA_AXI_PROT
      .S3_AWPROT    (s3_awprot),
      `endif
      .S3_AWVALID   (s3_awvalid),
      .S3_AWREADY   (s3_awready),
      `ifdef AMBA_QOS
      .S3_AWQOS     (s3_awqos),
      .S3_AWREGION  (s3_awregion),
      `endif
      `ifdef AMBA_AXI_AWUSER
      .S3_AWUSER    (s3_awuser),
      `endif
      .S3_WID       (s3_wid),
      .S3_WDATA     (s3_wdata),
      .S3_WSTRB     (s3_wstrb),
      .S3_WLAST     (s3_wlast),
      .S3_WVALID    (s3_wvalid),
      .S3_WREADY    (s3_wready),
      `ifdef AMBA_AXI_WUSER
      .S3_WUSER     (s3_wuser),
      `endif
      .S3_BID       (s3_bid),
      .S3_BRESP     (s3_bresp),
      .S3_BVALID    (s3_bvalid),
      .S3_BREADY    (s3_bready),
      `ifdef AMBA_AXI_BUSER
      .S3_BUSER     (s3_buser),
      `endif
      .S3_ARID      (s3_arid),
      .S3_ARADDR    (s3_araddr),
      .S3_ARLEN     (s3_arlen),
      .S3_ARLOCK    (s3_arlock),
      .S3_ARSIZE    (s3_arsize),
      .S3_ARBURST   (s3_arburst),
      `ifdef  AMBA_AXI_CACHE
      .S3_ARCACHE   (s3_arcache),
      `endif
      `ifdef AMBA_AXI_PROT
      .S3_ARPROT    (s3_arprot),
      `endif
      .S3_ARVALID   (s3_arvalid),
      .S3_ARREADY   (s3_arready),
      `ifdef AMBA_QOS
      .S3_ARQOS     (s3_arqos),
      .S3_ARREGION  (s3_arregion),
      `endif
      `ifdef AMBA_AXI_ARUSER
      .S3_ARUSER    (s3_aruser),
      `endif
      .S3_RID       (s3_rid),
      .S3_RDATA     (s3_rdata),
      .S3_RRESP     (s3_rresp),
      .S3_RLAST     (s3_rlast),
      .S3_RVALID    (s3_rvalid),
      .S3_RREADY    (s3_rready),
      `ifdef AMBA_AXI_RUSER
      .S3_RUSER     (s3_ruser),
      `endif


      .S4_AWID      (s4_awid),
      .S4_AWADDR    (s4_awaddr),
      .S4_AWLEN     (s4_awlen),
      .S4_AWLOCK    (s4_awlock),
      .S4_AWSIZE    (s4_awsize),
      .S4_AWBURST   (s4_awburst),
      `ifdef  AMBA_AXI_CACHE
      .S4_AWCACHE   (s4_awcache),
      `endif
      `ifdef AMBA_AXI_PROT
      .S4_AWPROT    (s4_awprot),
      `endif
      .S4_AWVALID   (s4_awvalid),
      .S4_AWREADY   (s4_awready),
      `ifdef AMBA_QOS
      .S4_AWQOS     (s4_awqos),
      .S4_AWREGION  (s4_awregion),
      `endif
      `ifdef AMBA_AXI_AWUSER
      .S4_AWUSER    (s4_awuser),
      `endif
      .S4_WID       (s4_wid),
      .S4_WDATA     (s4_wdata),
      .S4_WSTRB     (s4_wstrb),
      .S4_WLAST     (s4_wlast),
      .S4_WVALID    (s4_wvalid),
      .S4_WREADY    (s4_wready),
      `ifdef AMBA_AXI_WUSER
      .S4_WUSER     (s4_wuser),
      `endif
      .S4_BID       (s4_bid),
      .S4_BRESP     (s4_bresp),
      .S4_BVALID    (s4_bvalid),
      .S4_BREADY    (s4_bready),
      `ifdef AMBA_AXI_BUSER
      .S4_BUSER     (s4_buser),
      `endif
      .S4_ARID      (s4_arid),
      .S4_ARADDR    (s4_araddr),
      .S4_ARLEN     (s4_arlen),
      .S4_ARLOCK    (s4_arlock),
      .S4_ARSIZE    (s4_arsize),
      .S4_ARBURST   (s4_arburst),
      `ifdef  AMBA_AXI_CACHE
      .S4_ARCACHE   (s4_arcache),
      `endif
      `ifdef AMBA_AXI_PROT
      .S4_ARPROT    (s4_arprot),
      `endif
      .S4_ARVALID   (s4_arvalid),
      .S4_ARREADY   (s4_arready),
      `ifdef AMBA_QOS
      .S4_ARQOS     (s4_arqos),
      .S4_ARREGION  (s4_arregion),
      `endif
      `ifdef AMBA_AXI_ARUSER
      .S4_ARUSER    (s4_aruser),
      `endif
      .S4_RID       (s4_rid),
      .S4_RDATA     (s4_rdata),
      .S4_RRESP     (s4_rresp),
      .S4_RLAST     (s4_rlast),
      .S4_RVALID    (s4_rvalid),
      .S4_RREADY    (s4_rready),
      `ifdef AMBA_AXI_RUSER
      .S4_RUSER     (s4_ruser),
      `endif


      .S5_AWID      (s5_awid),
      .S5_AWADDR    (s5_awaddr),
      .S5_AWLEN     (s5_awlen),
      .S5_AWLOCK    (s5_awlock),
      .S5_AWSIZE    (s5_awsize),
      .S5_AWBURST   (s5_awburst),
      `ifdef  AMBA_AXI_CACHE
      .S5_AWCACHE   (s5_awcache),
      `endif
      `ifdef AMBA_AXI_PROT
      .S5_AWPROT    (s5_awprot),
      `endif
      .S5_AWVALID   (s5_awvalid),
      .S5_AWREADY   (s5_awready),
      `ifdef AMBA_QOS
      .S5_AWQOS     (s5_awqos),
      .S5_AWREGION  (s5_awregion),
      `endif
      `ifdef AMBA_AXI_AWUSER
      .S5_AWUSER    (s5_awuser),
      `endif
      .S5_WID       (s5_wid),
      .S5_WDATA     (s5_wdata),
      .S5_WSTRB     (s5_wstrb),
      .S5_WLAST     (s5_wlast),
      .S5_WVALID    (s5_wvalid),
      .S5_WREADY    (s5_wready),
      `ifdef AMBA_AXI_WUSER
      .S5_WUSER     (s5_wuser),
      `endif
      .S5_BID       (s5_bid),
      .S5_BRESP     (s5_bresp),
      .S5_BVALID    (s5_bvalid),
      .S5_BREADY    (s5_bready),
      `ifdef AMBA_AXI_BUSER
      .S5_BUSER     (s5_buser),
      `endif
      .S5_ARID      (s5_arid),
      .S5_ARADDR    (s5_araddr),
      .S5_ARLEN     (s5_arlen),
      .S5_ARLOCK    (s5_arlock),
      .S5_ARSIZE    (s5_arsize),
      .S5_ARBURST   (s5_arburst),
      `ifdef  AMBA_AXI_CACHE
      .S5_ARCACHE   (s5_arcache),
      `endif
      `ifdef AMBA_AXI_PROT
      .S5_ARPROT    (s5_arprot),
      `endif
      .S5_ARVALID   (s5_arvalid),
      .S5_ARREADY   (s5_arready),
      `ifdef AMBA_QOS
      .S5_ARQOS     (s5_arqos),
      .S5_ARREGION  (s5_arregion),
      `endif
      `ifdef AMBA_AXI_ARUSER
      .S5_ARUSER    (s5_aruser),
      `endif
      .S5_RID       (s5_rid),
      .S5_RDATA     (s5_rdata),
      .S5_RRESP     (s5_rresp),
      .S5_RLAST     (s5_rlast),
      .S5_RVALID    (s5_rvalid),
      .S5_RREADY    (s5_rready)
      `ifdef AMBA_AXI_RUSER
      .S5_RUSER     (s5_ruser)
      `endif
   );


   axi_sram_bridge u_axi_ram_bridge(
      .aclk         (sys_clk           ),
      .aresetn      (resetn            ),

      .ram_raddr    (ram_raddr         ),
      .ram_rdata    (ram_rdata         ),
      .ram_ren      (ram_ren           ),
      .ram_waddr    (ram_waddr         ),
      .ram_wdata    (ram_wdata         ),
      .ram_wen      (ram_wen           ),

      .m_awid       (s0_awid            ),           
      .m_awaddr     (s0_awaddr         ),
      //.m_awaddr     ({s0_awaddr[31:3], 3'b000}),
      .m_awlen      (s0_awlen          ),
      .m_awsize     (s0_awsize         ),
      .m_awburst    (s0_awburst        ),
      .m_awlock     (s0_awlock         ),
      .m_awcache    (s0_awcache        ),
      .m_awprot     (s0_awprot         ),
      .m_awvalid    (s0_awvalid        ),
      .m_awready    (s0_awready        ),
      .m_wid        (s0_wid             ),
      .m_wdata      (s0_wdata          ),
      .m_wstrb      (s0_wstrb          ),
      .m_wlast      (s0_wlast          ),
      .m_wvalid     (s0_wvalid         ),
      .m_wready     (s0_wready         ),
      .m_bid        (s0_bid             ),
      .m_bresp      (s0_bresp          ),
      .m_bvalid     (s0_bvalid         ),
      .m_bready     (s0_bready         ),
      
      .m_araddr     (s0_araddr         ),
      //.m_araddr     ({s0_araddr[31:3], 3'b000}         ),
      .m_arburst    (s0_arburst        ),
      .m_arcache    (s0_arcache        ),
      .m_arid       (s0_arid            ),
      .m_arlen      (s0_arlen          ),
      .m_arlock     (s0_arlock         ),
      .m_arprot     (s0_arprot         ),
      .m_arready    (s0_arready        ),
      .m_arsize     (s0_arsize         ),
      .m_arvalid    (s0_arvalid        ),

      .m_rdata      (s0_rdata          ),
      .m_rid        (s0_rid             ),
      .m_rlast      (s0_rlast          ),
      .m_rready     (s0_rready         ),
      .m_rresp      (s0_rresp          ),
      .m_rvalid     (s0_rvalid         ) 
      );



   axi_sram_bridge u_axi_vga_bridge(
      .aclk         (sys_clk           ),
      .aresetn      (resetn            ),

      .ram_raddr    (vga_raddr         ),
      .ram_rdata    (vga_rdata         ),
      .ram_ren      (vga_ren           ),
      .ram_waddr    (vga_waddr         ),
      .ram_wdata    (vga_wdata         ),
      .ram_wen      (vga_wen           ),

      .m_awid       (s1_awid            ),           
      .m_awaddr     (s1_awaddr         ),
      .m_awlen      (s1_awlen          ),
      .m_awsize     (s1_awsize         ),
      .m_awburst    (s1_awburst        ),
      .m_awlock     (s1_awlock         ),
      .m_awcache    (s1_awcache        ),
      .m_awprot     (s1_awprot         ),
      .m_awvalid    (s1_awvalid        ),
      .m_awready    (s1_awready        ),
      .m_wid        (s1_wid             ),
      .m_wdata      (s1_wdata          ),
      .m_wstrb      (s1_wstrb          ),
      .m_wlast      (s1_wlast          ),
      .m_wvalid     (s1_wvalid         ),
      .m_wready     (s1_wready         ),
      .m_bid        (s1_bid             ),
      .m_bresp      (s1_bresp          ),
      .m_bvalid     (s1_bvalid         ),
      .m_bready     (s1_bready         ),
      
      .m_araddr     (s1_araddr         ),
      .m_arburst    (s1_arburst        ),
      .m_arcache    (s1_arcache        ),
      .m_arid       (s1_arid            ),
      .m_arlen      (s1_arlen          ),
      .m_arlock     (s1_arlock         ),
      .m_arprot     (s1_arprot         ),
      .m_arready    (s1_arready        ),
      .m_arsize     (s1_arsize         ),
      .m_arvalid    (s1_arvalid        ),

      .m_rdata      (s1_rdata          ),
      .m_rid        (s1_rid             ),
      .m_rlast      (s1_rlast          ),
      .m_rready     (s1_rready         ),
      .m_rresp      (s1_rresp          ),
      .m_rvalid     (s1_rvalid         )
      );


   axi_sram_bridge u_axi_peri_bridge(
      .aclk         (sys_clk           ),
      .aresetn      (resetn            ),

      .ram_raddr    (peri_raddr        ),
      .ram_rdata    (peri_rdata        ),
      .ram_ren      (peri_ren          ),
      .ram_waddr    (peri_waddr        ),
      .ram_wdata    (peri_wdata        ),
      .ram_wen      (peri_wen          ),

      .m_awid       (s2_awid            ),           
      .m_awaddr     (s2_awaddr         ),
      .m_awlen      (s2_awlen          ),
      .m_awsize     (s2_awsize         ),
      .m_awburst    (s2_awburst        ),
      .m_awlock     (s2_awlock         ),
      .m_awcache    (s2_awcache        ),
      .m_awprot     (s2_awprot         ),
      .m_awvalid    (s2_awvalid        ),
      .m_awready    (s2_awready        ),
      .m_wid        (s2_wid             ),
      .m_wdata      (s2_wdata          ),
      .m_wstrb      (s2_wstrb          ),
      .m_wlast      (s2_wlast          ),
      .m_wvalid     (s2_wvalid         ),
      .m_wready     (s2_wready         ),
      .m_bid        (s2_bid             ),
      .m_bresp      (s2_bresp          ),
      .m_bvalid     (s2_bvalid         ),
      .m_bready     (s2_bready         ),
      
      .m_araddr     (s2_araddr         ),
      .m_arburst    (s2_arburst        ),
      .m_arcache    (s2_arcache        ),
      .m_arid       (s2_arid            ),
      .m_arlen      (s2_arlen          ),
      .m_arlock     (s2_arlock         ),
      .m_arprot     (s2_arprot         ),
      .m_arready    (s2_arready        ),
      .m_arsize     (s2_arsize         ),
      .m_arvalid    (s2_arvalid        ),

      .m_rdata      (s2_rdata          ),
      .m_rid        (s2_rid             ),
      .m_rlast      (s2_rlast          ),
      .m_rready     (s2_rready         ),
      .m_rresp      (s2_rresp          ),
      .m_rvalid     (s2_rvalid         )
      );

   axi_burst_master_to_avalon16 #(
       //.AXI_ADDR_WIDTH(ADDR_WIDTH),
       .AXI_ADDR_WIDTH(32),
       //.AXI_DATA_WIDTH(DATA_WIDTH),
       .AXI_DATA_WIDTH(64),
       .AVALON_ADDR_WIDTH(AVALON_ADDR_WIDTH),
       .AVALON_DATA_WIDTH(AVALON_DATA_WIDTH),
       .AXI_MAX_BURST(16),
       .FIFO_DEPTH(32)
   ) u_axi_avalon_bridge (
      .clk            (sys_clk),
      .reset_n        (resetn),
   
      // AXI Slave Interface
      .s_awid         (s3_awid),
      //.s_awaddr       (s3_awaddr),
      .s_awaddr       ({s3_awaddr[31:3], 3'b000}),
      .s_awlen        (s3_awlen),
      .s_awsize       (s3_awsize),
      .s_awburst      (s3_awburst),
      .s_awvalid      (s3_awvalid),
      .s_awready      (s3_awready),
   
      //.s_wid          (s3_wid), // AXI4 no wid
      .s_wdata        (s3_wdata),
      .s_wstrb        (s3_wstrb),
      .s_wlast        (s3_wlast),
      .s_wvalid       (s3_wvalid),
      .s_wready       (s3_wready),
   
      .s_bid          (s3_bid),
      .s_bresp        (s3_bresp),
      .s_bvalid       (s3_bvalid),
      .s_bready       (s3_bready),
   
      .s_arid         (s3_arid),
      //.s_araddr       (s3_araddr),
      .s_araddr       ({s3_araddr[31:3], 3'b000}),
      .s_arlen        (s3_arlen),
      .s_arsize       (s3_arsize),
      .s_arburst      (s3_arburst),
      .s_arvalid      (s3_arvalid),
      .s_arready      (s3_arready),
   
      .s_rid          (s3_rid),
      .s_rdata        (s3_rdata),
      .s_rresp        (s3_rresp),
      .s_rlast        (s3_rlast),
      .s_rvalid       (s3_rvalid),
      .s_rready       (s3_rready),
   
      // Avalon Master Interface
      .m_address      (av0_address),
      .m_write        (av0_write),
      .m_read         (av0_read),
      .m_writedata    (av0_writedata),
      .m_readdata     (av0_readdata),
      .m_byteenable   (av0_byteenable),
      .m_waitrequest  (av0_waitrequest),
      .m_readdatavalid(av0_readdatavalid),
      .m_burstcount   (av0_burstcount)
   );

   axi_burst_master_to_avalon16 #(
       //.AXI_ADDR_WIDTH(ADDR_WIDTH),
       .AXI_ADDR_WIDTH(32),
       //.AXI_DATA_WIDTH(DATA_WIDTH),
       .AXI_DATA_WIDTH(64),
       .AVALON_ADDR_WIDTH(AVALON_ADDR_WIDTH),
       .AVALON_DATA_WIDTH(AVALON_DATA_WIDTH),
       .AXI_MAX_BURST(16),
       .FIFO_DEPTH(32)
   ) u_axi_avalon_bridge1 (
      .clk            (sys_clk),
      .reset_n        (resetn),
   
      // AXI Slave Interface
      .s_awid         (s4_awid),
      //.s_awaddr       (s4_awaddr),
      .s_awaddr       ({s4_awaddr[31:3], 3'b000}),
      .s_awlen        (s4_awlen),
      .s_awsize       (s4_awsize),
      .s_awburst      (s4_awburst),
      .s_awvalid      (s4_awvalid),
      .s_awready      (s4_awready),
   
      //.s_wid          (s4_wid), // AXI4 no wid
      .s_wdata        (s4_wdata),
      .s_wstrb        (s4_wstrb),
      .s_wlast        (s4_wlast),
      .s_wvalid       (s4_wvalid),
      .s_wready       (s4_wready),
   
      .s_bid          (s4_bid),
      .s_bresp        (s4_bresp),
      .s_bvalid       (s4_bvalid),
      .s_bready       (s4_bready),
   
      .s_arid         (s4_arid),
      //.s_araddr       (s4_araddr),
      .s_araddr       ({s4_araddr[31:3], 3'b000}),
      .s_arlen        (s4_arlen),
      .s_arsize       (s4_arsize),
      .s_arburst      (s4_arburst),
      .s_arvalid      (s4_arvalid),
      .s_arready      (s4_arready),
   
      .s_rid          (s4_rid),
      .s_rdata        (s4_rdata),
      .s_rresp        (s4_rresp),
      .s_rlast        (s4_rlast),
      .s_rvalid       (s4_rvalid),
      .s_rready       (s4_rready),
   
      // Avalon Master Interface
      .m_address      (av1_address),
      .m_write        (av1_write),
      .m_read         (av1_read),
      .m_writedata    (av1_writedata),
      .m_readdata     (av1_readdata),
      .m_byteenable   (av1_byteenable),
      .m_waitrequest  (av1_waitrequest),
      .m_readdatavalid(av1_readdatavalid),
      .m_burstcount   (av1_burstcount)
   );

   sram ram(
      .clock        (sys_clk         ),
      .rdaddress    (ram_raddr[14:3] ),
      .q            (ram_rdata       ),
      .rden         (ram_ren         ),
      .wraddress    (ram_waddr[14:3] ),
      .data         (ram_wdata       ),
      .byteena_a    (ram_wen         ),
      .wren         (|ram_wen        )
      );


   text80x25 textvga (
      .clk           (vga_clk         ),
      .vga_hsync     (vga_hsync       ),
      .vga_vsync     (vga_vsync       ),
      .vga_rgb       (vga_rgb         ),

      //.write_address (vga_ramaddr_write    ),
      //.write_data    (vga_data_write       ),
      //.write_en      (vgaram_ena & memwrite )

      .ram_clk       (sys_clk         ),
      .write_address (vga_waddr[10:2] ),
      .write_data    (vga_wdata       ),
      .write_byteena (vga_wen         ),
      .write_en      (|vga_wen        )
      );

   assign vga_rdata = `DATA_WIDTH'h0;



   wire uart_intr;


   peripherals u_peri(
      .clk                             (sys_clk),
      .uart_clk                        (uart_clk),
      .resetn                          (resetn),
      .rdaddress                       (peri_raddr),
      .rdata                           (peri_rdata),
      .rden                            (peri_ren),
      .wraddress                       (peri_waddr),
      .wdata                           (peri_wdata),
      .wrbyteena                       (peri_wen),
      .wren                            (|peri_wen),
      
      .uart_rx                         (uart_rx),
      .uart_tx                         (uart_tx),
      .uart_intr                       (uart_intr),

      .sd_clk                          (sd_clk),
      .sd_clk_shift180                 (sd_clk_shift180),
      .sd_miso                         (sd_miso),
      .sd_mosi                         (sd_mosi),
      .sd_cs_n                         (sd_cs_n),
      .sd_clk_dev                      (sd_clk_dev)
      );



//   ALTDDIO_OUT #(
//       .EXTEND_OE_DISABLE("OFF"),
//       .INTENDED_DEVICE_FAMILY("Cyclone IV E"),
//       .WIDTH(1)
//   ) u_sdram_clk (
//       .datain_h(1'b0),
//       .datain_l(1'b1),
//       .outclock(pll_clk_out_75mhz_shift),  // 使用相移时钟
//       //.outclock(pll_clk_out_75mhz),  // 使用相移时钟
//       .outclocken(1'b1),
//       .dataout(sdram_clk),
//       .oe(1'b1),
//       .aclr(~reset_n)
//   );
      
   sdram_controller u_sdram0_ctrl (
      .clk            (sys_clk),
      //.clk            (pll_clk_out_75mhz),
      .reset_n        (resetn),

      .az_addr        (av0_address[23:0]),     // Address from bridge
      .az_be_n        (~av0_byteenable),       // Byte enable (convert to low active)
      .az_cs          (av0_write | av0_read),   // Chip select when read or write active
      .az_data        (av0_writedata),         // Write data from bridge
      .az_rd_n        (~av0_read),             // Read strobe (low active)
      .az_wr_n        (~av0_write),            // Write strobe (low active)
      
      .za_data        (av0_readdata),          // Read data to bridge
      .za_valid       (av0_readdatavalid),     // Read data valid
      .za_waitrequest (av0_waitrequest),       // Wait request
      
      // SDRAM Physical Interface (to external SDRAM chip)
      .zs_addr        (sdram0_addr),
      .zs_ba          (sdram0_ba),
      .zs_cas_n       (sdram0_cas_n),
      .zs_cke         (sdram0_cke),
      .zs_cs_n        (sdram0_cs_n),
      .zs_dq          (sdram0_dq),
      .zs_dqm         (sdram0_dqm),
      .zs_ras_n       (sdram0_ras_n),
      .zs_we_n        (sdram0_we_n)
   );

   sdram_controller u_sdram1_ctrl (
      .clk            (sys_clk),
      //.clk            (pll_clk_out_75mhz),
      .reset_n        (resetn),

      .az_addr        (av1_address[23:0]),     // Address from bridge
      .az_be_n        (~av1_byteenable),       // Byte enable (convert to low active)
      .az_cs          (av1_write | av1_read),   // Chip select when read or write active
      .az_data        (av1_writedata),         // Write data from bridge
      .az_rd_n        (~av1_read),             // Read strobe (low active)
      .az_wr_n        (~av1_write),            // Write strobe (low active)
      
      .za_data        (av1_readdata),          // Read data to bridge
      .za_valid       (av1_readdatavalid),     // Read data valid
      .za_waitrequest (av1_waitrequest),       // Wait request
      
      // SDRAM Physical Interface (to external SDRAM chip)
      .zs_addr        (sdram1_addr),
      .zs_ba          (sdram1_ba),
      .zs_cas_n       (sdram1_cas_n),
      .zs_cke         (sdram1_cke),
      .zs_cs_n        (sdram1_cs_n),
      .zs_dq          (sdram1_dq),
      .zs_dqm         (sdram1_dqm),
      .zs_ras_n       (sdram1_ras_n),
      .zs_we_n        (sdram1_we_n)
   );

   // need a pic here
   assign ext_intr = uart_intr;

endmodule // soc2_top
