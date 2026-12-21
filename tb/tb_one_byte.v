// SPDX-License-Identifier: Apache-2.0
`timescale 1ns/1ps
// One-byte transmit demo for waveform screenshot (Day-0 check)
module tb_one_byte;
  localparam PRESCALE = 2;              // 1 bit = prescale*8 = 16 clocks
  reg clk = 0, rst = 1;
  always #5 clk = ~clk;                 // 10 ns clock

  reg  [7:0] s_tdata = 8'hA5;           // 1010_0101, sent LSB first: 1,0,1,0,0,1,0,1
  reg        s_tvalid = 0;
  wire       s_tready, txd, tx_busy, rx_busy, rx_overrun_error, rx_frame_error;
  wire [7:0] m_tdata;  wire m_tvalid;
  reg        m_tready = 1;

  uart #(.DATA_WIDTH(8)) dut (
    .clk(clk), .rst(rst),
    .s_axis_tdata(s_tdata), .s_axis_tvalid(s_tvalid), .s_axis_tready(s_tready),
    .m_axis_tdata(m_tdata), .m_axis_tvalid(m_tvalid), .m_axis_tready(m_tready),
    .rxd(txd), .txd(txd),               // loopback so the RX output is visible too
    .tx_busy(tx_busy), .rx_busy(rx_busy),
    .rx_overrun_error(rx_overrun_error), .rx_frame_error(rx_frame_error),
    .prescale(PRESCALE[15:0])
  );

  initial begin
    repeat (5) @(posedge clk);  rst <= 0;
    repeat (5) @(posedge clk);
    s_tvalid <= 1;                       // offer the byte
    @(posedge clk); while (!s_tready) @(posedge clk);
    s_tvalid <= 0;                       // accepted
    repeat (14*16) @(posedge clk);       // frame = 10 bits, plus margin for RX
    $display("sent 0xA5, received 0x%h (valid seen: see waveform)", m_tdata);
    $finish;
  end
  initial begin $dumpfile("one_byte.vcd"); $dumpvars(0, tb_one_byte); end
endmodule
