`timescale 1ns/1ps
module tb_uart;
  localparam PRESCALE = 2;
  localparam BIT      = PRESCALE*8;   // clocks per bit (prescale x 8)
  localparam TO       = BIT*40;

  reg clk = 0, rst = 1;
  always #5 clk = ~clk;               // 10 ns period

  reg  [7:0] s_tdata = 0;  reg s_tvalid = 0;  wire s_tready;
  wire [7:0] m_tdata;      wire m_tvalid;     reg m_tready = 0;
  wire txd, tx_busy, rx_busy, rx_overrun_error, rx_frame_error;

  reg loop_en = 0, rxd_tb = 1;
  wire rxd = loop_en ? txd : rxd_tb;

  uart #(.DATA_WIDTH(8)) dut (
    .clk(clk), .rst(rst),
    .s_axis_tdata(s_tdata), .s_axis_tvalid(s_tvalid), .s_axis_tready(s_tready),
    .m_axis_tdata(m_tdata), .m_axis_tvalid(m_tvalid), .m_axis_tready(m_tready),
    .rxd(rxd), .txd(txd),
    .tx_busy(tx_busy), .rx_busy(rx_busy),
    .rx_overrun_error(rx_overrun_error), .rx_frame_error(rx_frame_error),
    .prescale(PRESCALE[15:0])
  );

  integer errors = 0, e0;
  task check(input cond, input [255:0] msg);
    if (!cond) begin errors = errors + 1; $display("  FAIL: %0s", msg); end
  endtask
  task done(input [255:0] name);
    if (errors == e0) $display("[PASS] %0s", name);
    else              $display("[FAIL] %0s", name);
  endtask

  // error flags are 1-cycle pulses, so latch them
  reg frame_seen = 0, overrun_seen = 0;
  always @(posedge clk) begin
    if (rx_frame_error)   frame_seen   <= 1;
    if (rx_overrun_error) overrun_seen <= 1;
  end

  task do_reset;
    begin
      rst <= 1; s_tvalid <= 0; m_tready <= 0; rxd_tb <= 1; loop_en = 0;
      repeat (5) @(posedge clk);
      rst <= 0;
      repeat (3) @(posedge clk);
      frame_seen = 0; overrun_seen = 0;
    end
  endtask

  task send_byte(input [7:0] d);
    begin
      s_tdata <= d; s_tvalid <= 1;
      @(posedge clk);
      while (!s_tready) @(posedge clk);
      s_tvalid <= 0;
    end
  endtask

  task rx_frame(input [7:0] d, input stop);
    integer k;
    begin
      rxd_tb <= 0; repeat (BIT) @(posedge clk);
      for (k = 0; k < 8; k = k + 1) begin
        rxd_tb <= d[k]; repeat (BIT) @(posedge clk);
      end
      rxd_tb <= stop;  repeat (BIT) @(posedge clk);
      rxd_tb <= 1;     repeat (BIT) @(posedge clk);
    end
  endtask

  task wait_valid;
    integer w;
    begin
      w = 0;
      while (!m_tvalid && w < TO) begin @(posedge clk); w = w + 1; end
      check(w < TO, "timeout waiting for m_axis_tvalid");
    end
  endtask

  task consume;
    begin
      @(posedge clk); m_tready <= 1;
      @(posedge clk); m_tready <= 0;
      @(posedge clk);
    end
  endtask

  reg [7:0] exp_mem [0:255];
  integer rx_cnt = 0, mism = 0, seed = 32'h1234;
  reg mon_en = 0;
  always @(posedge clk)
    if (mon_en && m_tvalid && m_tready) begin
      if (rx_cnt < 256 && m_tdata !== exp_mem[rx_cnt]) mism = mism + 1;
      rx_cnt = rx_cnt + 1;
    end

  integer i, n;
  time t0, t1;
  reg [7:0] got;
  reg stop_bit, busy_seen;

  initial begin #50_000_000; $display("GLOBAL TIMEOUT"); $finish; end

  initial begin
    // F1
    e0 = errors; do_reset;
    check(txd === 1'b1,      "F1 txd not high after reset");
    check(tx_busy === 1'b0,  "F1 tx_busy not low");
    check(rx_busy === 1'b0,  "F1 rx_busy not low");
    check(m_tvalid === 1'b0, "F1 stream output valid after reset");
    done("F1 reset");

    // F2: 0xA5 LSB first = 1,0,1,0,0,1,0,1
    e0 = errors; do_reset;
    fork
      send_byte(8'hA5);
      begin : mon
        @(negedge txd); t0 = $time;
        busy_seen = tx_busy;
        @(txd);         t1 = $time;
        check((t1 - t0) == BIT*10, "F2 start bit width != prescale*8 clocks");
        repeat (BIT/2) @(posedge clk); got[0] = txd;
        for (i = 1; i < 8; i = i + 1) begin
          repeat (BIT) @(posedge clk); got[i] = txd;
        end
        repeat (BIT) @(posedge clk); stop_bit = txd;
      end
    join
    check(busy_seen === 1'b1, "F2 tx_busy not high during frame");
    check(got === 8'hA5,      "F2 data bits wrong or not LSB first");
    check(stop_bit === 1'b1,  "F2 stop bit not high");
    done("F2 transmit one byte");

    // F3
    e0 = errors; do_reset;
    rxd_tb = 1; repeat (BIT) @(posedge clk);
    fork
      rx_frame(8'h3C, 1'b1);
      begin wait_valid; check(m_tdata === 8'h3C, "F3 wrong data"); end
    join
    check(!frame_seen && !overrun_seen, "F3 unexpected error flag");
    consume;
    check(m_tvalid === 1'b0, "F3 valid did not clear after read");
    done("F3 receive one byte");

    // F4
    e0 = errors; do_reset;
    for (i = 0; i < 256; i = i + 1) exp_mem[i] = $random(seed);
    rx_cnt = 0; mism = 0; loop_en = 1; m_tready <= 1; mon_en = 1;
    for (i = 0; i < 256; i = i + 1) send_byte(exp_mem[i]);
    n = 0;
    while (rx_cnt < 256 && n < 20*BIT) begin @(posedge clk); n = n + 1; end
    mon_en = 0;
    check(rx_cnt == 256, "F4 not all 256 bytes received");
    check(mism == 0,     "F4 data mismatches");
    check(!frame_seen && !overrun_seen, "F4 error flag set");
    $display("  F4: received=%0d mismatches=%0d", rx_cnt, mism);
    done("F4 loopback 256 bytes");

    // F5
    e0 = errors; do_reset;
    repeat (BIT) @(posedge clk);
    rx_frame(8'h55, 1'b0);
    repeat (2*BIT) @(posedge clk);
    check(frame_seen === 1'b1, "F5 rx_frame_error not set");
    check(m_tvalid === 1'b0,   "F5 bad frame should not be output");
    done("F5 framing error");

    // F6
    e0 = errors; do_reset;
    repeat (BIT) @(posedge clk);
    rx_frame(8'h11, 1'b1);
    check(m_tvalid === 1'b1 && m_tdata === 8'h11, "F6 first byte not held");
    check(!overrun_seen, "F6 overrun set too early");
    rx_frame(8'h22, 1'b1);
    repeat (2*BIT) @(posedge clk);
    check(overrun_seen === 1'b1, "F6 rx_overrun_error not set");
    done("F6 overrun");

    $display("-----------------------------------");
    if (errors == 0) $display("ALL TESTS PASSED (F1-F6)");
    else             $display("%0d CHECK(S) FAILED", errors);
    $finish;
  end
endmodule
