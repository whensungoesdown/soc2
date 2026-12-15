`timescale 1ns/1ps

//
// soc2_test11_sdram_bridge: AXI handshake regression test for the SDRAM
// bridge (axi_burst_master_to_avalon16).
//
// Phase 1: a read on its own must complete (4 Avalon sub-reads, one AXI R).
// Phase 2: AWVALID and ARVALID presented in the same IDLE cycle, as the CPU
//          BIU does when a buffered store is draining and the IFU/LSU issues
//          a read.  The write must complete AND the read must still complete.
//
// Before the fix, the bridge asserted AWREADY and ARREADY together in IDLE,
// accepted only the write and silently dropped the read handshake; the CPU
// BIU then waited forever for RLAST and the core froze.
//
module top_tb;

   reg clk = 0;
   reg reset_n = 0;

   // AXI write address channel
   reg  [3:0]  s_awid = 4'd1;
   reg  [31:0] s_awaddr = 32'h02000100;
   reg  [7:0]  s_awlen = 8'd0;
   reg  [2:0]  s_awsize = 3'd3;
   reg  [1:0]  s_awburst = 2'b01;
   reg         s_awvalid = 0;
   wire        s_awready;

   // AXI write data channel
   reg  [63:0] s_wdata = 64'h1122334455667788;
   reg  [7:0]  s_wstrb = 8'hff;
   reg         s_wlast = 1;
   reg         s_wvalid = 0;
   wire        s_wready;

   // AXI write response channel
   wire [3:0]  s_bid;
   wire [1:0]  s_bresp;
   wire        s_bvalid;
   reg         s_bready = 1;

   // AXI read address channel
   reg  [3:0]  s_arid = 4'd1;
   reg  [31:0] s_araddr = 32'h02000200;
   reg  [7:0]  s_arlen = 8'd0;
   reg  [2:0]  s_arsize = 3'd3;
   reg  [1:0]  s_arburst = 2'b01;
   reg         s_arvalid = 0;
   wire        s_arready;

   // AXI read data channel
   wire [3:0]  s_rid;
   wire [63:0] s_rdata;
   wire [1:0]  s_rresp;
   wire        s_rlast;
   wire        s_rvalid;
   reg         s_rready = 1;

   // Avalon master interface
   wire [23:0] m_address;
   wire        m_write;
   wire        m_read;
   wire [15:0] m_writedata;
   reg  [15:0] m_readdata = 16'hBEEF;
   wire [1:0]  m_byteenable;
   reg         m_waitrequest = 0;
   reg         m_readdatavalid = 0;
   wire        m_burstcount;

   axi_burst_master_to_avalon16 dut (
      .clk             (clk),
      .reset_n         (reset_n),
      .s_awid          (s_awid),
      .s_awaddr        (s_awaddr),
      .s_awlen         (s_awlen),
      .s_awsize        (s_awsize),
      .s_awburst       (s_awburst),
      .s_awvalid       (s_awvalid),
      .s_awready       (s_awready),
      .s_wdata         (s_wdata),
      .s_wstrb         (s_wstrb),
      .s_wlast         (s_wlast),
      .s_wvalid        (s_wvalid),
      .s_wready        (s_wready),
      .s_bid           (s_bid),
      .s_bresp         (s_bresp),
      .s_bvalid        (s_bvalid),
      .s_bready        (s_bready),
      .s_arid          (s_arid),
      .s_araddr        (s_araddr),
      .s_arlen         (s_arlen),
      .s_arsize        (s_arsize),
      .s_arburst       (s_arburst),
      .s_arvalid       (s_arvalid),
      .s_arready       (s_arready),
      .s_rid           (s_rid),
      .s_rdata         (s_rdata),
      .s_rresp         (s_rresp),
      .s_rlast         (s_rlast),
      .s_rvalid        (s_rvalid),
      .s_rready        (s_rready),
      .m_address       (m_address),
      .m_write         (m_write),
      .m_read          (m_read),
      .m_writedata     (m_writedata),
      .m_readdata      (m_readdata),
      .m_byteenable    (m_byteenable),
      .m_waitrequest   (m_waitrequest),
      .m_readdatavalid (m_readdatavalid),
      .m_burstcount    (m_burstcount)
   );

   // Simple Avalon SDRAM slave: accepts everything, returns a fixed 16-bit
   // value one cycle after each read.  The bridge composes four sub-reads
   // into one 64-bit R beat, so the expected R data is all 0xBEEF.
   reg read_q;
   always @(posedge clk or negedge reset_n) begin
      if (!reset_n) begin
         read_q          <= 1'b0;
         m_readdatavalid <= 1'b0;
      end else begin
         read_q          <= m_read & ~m_waitrequest;
         m_readdatavalid <= read_q;
      end
   end

   // AXI master handshake: deassert VALID when the matching READY is seen.
   always @(posedge clk) begin
      if (!reset_n) begin
         s_awvalid <= 1'b0;
         s_wvalid  <= 1'b0;
         s_arvalid <= 1'b0;
      end else begin
         if (s_awvalid && s_awready) s_awvalid <= 1'b0;
         if (s_wvalid  && s_wready ) s_wvalid  <= 1'b0;
         if (s_arvalid && s_arready) s_arvalid <= 1'b0;
      end
   end

   integer av_reads;
   integer av_writes;
   integer r_beats;
   integer b_beats;
   reg     r_last_seen;
   reg [63:0] r_data_seen;

   initial begin
      av_reads    = 0;
      av_writes   = 0;
      r_beats     = 0;
      b_beats     = 0;
      r_last_seen = 0;
      r_data_seen = 0;
   end

   always @(posedge clk) begin
      if (reset_n) begin
         if (m_read  && !m_waitrequest) av_reads  = av_reads  + 1;
         if (m_write && !m_waitrequest) av_writes = av_writes + 1;

         if (s_rvalid && s_rready) begin
            r_beats     = r_beats + 1;
            r_data_seen = s_rdata;
            if (s_rlast)
              r_last_seen = 1'b1;
         end

         if (s_bvalid && s_bready)
           b_beats = b_beats + 1;
      end
   end

   task do_reset;
      begin
         reset_n = 1'b0;
         repeat (4) @(posedge clk);
         reset_n = 1'b1;
         repeat (2) @(posedge clk);
      end
   endtask

   reg [63:0] expected;
   integer    errors;

   integer p1_reads;
   integer p1_rbeats;
   integer p1_writes;
   integer p1_bbeats;

   initial begin
      expected = 64'hBEEFBEEFBEEFBEEF;
      errors   = 0;

      // ---------- Phase 1: read only ----------
      do_reset;
      @(negedge clk);
      s_araddr  = 32'h02000000;
      s_arvalid <= 1'b1;
      repeat (100) @(posedge clk);
      @(negedge clk);

      p1_reads  = av_reads;
      p1_rbeats = r_beats;
      p1_writes = av_writes;
      p1_bbeats = b_beats;

      $display("PHASE1: avalon reads=%0d, R beats=%0d, rlast=%b, rdata=0x%016x",
               p1_reads, p1_rbeats, r_last_seen, r_data_seen);
      if (p1_reads != 4) begin
         $display("  ERROR: expected 4 Avalon sub-reads");
         errors = errors + 1;
      end
      if (p1_rbeats != 1) begin
         $display("  ERROR: expected 1 R beat");
         errors = errors + 1;
      end
      if (!r_last_seen) begin
         $display("  ERROR: RLAST missing");
         errors = errors + 1;
      end
      if (r_data_seen !== expected) begin
         $display("  ERROR: R data 0x%016x, expected 0x%016x", r_data_seen, expected);
         errors = errors + 1;
      end

      // ---------- Phase 2: AW and AR valid in the same IDLE cycle ----------
      do_reset;
      @(negedge clk);
      s_awaddr  = 32'h02000100;
      s_awvalid <= 1'b1;
      s_wdata   = 64'h1122334455667788;
      s_wvalid  <= 1'b1;
      s_araddr  = 32'h02000200;
      s_arvalid <= 1'b1;
      repeat (300) @(posedge clk);
      @(negedge clk);

      $display("PHASE2: Avalon writes=%0d, B beats=%0d, Avalon reads=%0d, R beats=%0d, rlast=%b, rdata=0x%016x",
               av_writes, b_beats, av_reads - p1_reads, r_beats - p1_rbeats,
               r_last_seen, r_data_seen);
      if ((av_writes - p1_writes) != 4) begin
         $display("  ERROR: expected 4 Avalon sub-writes");
         errors = errors + 1;
      end
      if ((b_beats - p1_bbeats) != 1) begin
         $display("  ERROR: expected 1 B response");
         errors = errors + 1;
      end
      if ((av_reads - p1_reads) != 4) begin
         $display("  ERROR: the read was dropped (expected 4 Avalon sub-reads after the write)");
         errors = errors + 1;
      end
      if ((r_beats - p1_rbeats) != 1) begin
         $display("  ERROR: the read did not complete after the write");
         errors = errors + 1;
      end
      if (r_data_seen !== expected) begin
         $display("  ERROR: R data 0x%016x, expected 0x%016x", r_data_seen, expected);
         errors = errors + 1;
      end

      if (errors == 0)
        pass_banner;
      else
        begin
           $display("%0d error(s)\n", errors);
           fail_banner;
        end
      $finish;
   end

   always #5 clk = ~clk;

   task pass_banner;
      begin
	 $display("\nPASS!\n");
	 $display("\033[0;32m");
	 $display("**************************************************");
	 $display("*                                                *");
	 $display("*      * * *       *        * * *     * * *      *");
	 $display("*      *    *     * *      *         *           *");
	 $display("*      * * *     *   *      * * *     * * *      *");
	 $display("*      *        * * * *          *         *     *");
	 $display("*      *       *       *    * * *     * * *      *");
	 $display("*                                                *");
	 $display("**************************************************");
	 $display("\n");
	 $display("\033[0m");
      end
   endtask

   task fail_banner;
      begin
	 $display("\nFAIL!\n");
	 $display("\033[0;31m");
	 $display("**************************************************");
	 $display("*                                                *");
	 $display("*      * * *       *         ***      *          *");
	 $display("*      *          * *         *       *          *");
	 $display("*      * * *     *   *        *       *          *");
	 $display("*      *        * * * *       *       *          *");
	 $display("*      *       *       *     ***      * * *      *");
	 $display("*                                                *");
	 $display("**************************************************");
	 $display("\n");
	 $display("\033[0m");
      end
   endtask

endmodule
