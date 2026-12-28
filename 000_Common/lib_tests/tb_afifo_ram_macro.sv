// Test of m_vlsit_afifo_ram_macro: power-of-2 and exact depths, two unrelated clocks, reference memory.
`timescale 1ns/1ps

module tb_afifo_ram_macro #(
  parameter int DEPTH = 8,
  parameter int DATA_W = 32
);
  localparam int ADDR_W = $clog2(DEPTH);

  logic              clk_wr = 1'b0;
  logic              clk_rd = 1'b0;
  logic              wr_en_n = 1'b1;
  logic              rd_en_n = 1'b1;
  logic [ADDR_W-1:0] wr_addr = '0;
  logic [ADDR_W-1:0] rd_addr = '0;
  logic [DATA_W-1:0] wr_data = '0;
  logic [DATA_W-1:0] rd_data;
  logic [DATA_W-1:0] ref_mem [0:DEPTH-1];
  logic [DATA_W-1:0] exp_hold;
  int                n_err = 0;
  int                n_chk = 0;

  always #3 clk_wr = ~clk_wr;
  always #5 clk_rd = ~clk_rd;

  m_vlsit_afifo_ram_macro #(
    .PARA_AFIFO_DEPTH  (DEPTH),
    .PARA_AFIFO_DATA_W (DATA_W)
  ) u_dut (
    .i_clk_wr  (clk_wr),
    .i_wr_en_n (wr_en_n),
    .i_wr_addr (wr_addr),
    .i_wr_data (wr_data),
    .i_clk_rd  (clk_rd),
    .i_rd_en_n (rd_en_n),
    .i_rd_addr (rd_addr),
    .o_rd_data (rd_data)
  );

  task automatic t_write(input int a, input logic [DATA_W-1:0] d, input logic en_n);
    @(negedge clk_wr);
    wr_addr = ADDR_W'(a);
    wr_data = d;
    wr_en_n = en_n;
    @(negedge clk_wr);
    wr_en_n = 1'b1;
    if (!en_n && a < DEPTH) ref_mem[a] = d;
  endtask

  task automatic t_read(input int a, input logic [DATA_W-1:0] e);
    @(negedge clk_rd);
    rd_addr = ADDR_W'(a);
    rd_en_n = 1'b0;
    @(negedge clk_rd);
    rd_en_n = 1'b1;
    n_chk++;
    if (rd_data !== e) begin
      n_err++;
      if (n_err < 10) $display("ERROR depth %0d address %0d read %h expected %h", DEPTH, a, rd_data, e);
    end
  endtask

  initial begin
    // Every word gets its own value; an aliased or missing word is found by the read of all words.
    for (int i = 0; i < DEPTH; i++) t_write(i, DATA_W'(32'h5A00_0000 + i), 1'b0);
    for (int i = 0; i < DEPTH; i++) t_read(i, ref_mem[i]);
    // A write with the enable at 1 changes nothing.
    t_write(DEPTH - 1, '1, 1'b1);
    t_read(DEPTH - 1, ref_mem[DEPTH-1]);
    // The read data holds while the read enable is 1.
    exp_hold = rd_data;
    @(negedge clk_rd) rd_addr = '0;
    repeat (2) @(negedge clk_rd);
    n_chk++;
    if (rd_data !== exp_hold) n_err++;
    // Illegal write above the last word: no legal word changes.
    if ((1 << ADDR_W) > DEPTH) begin
      for (int i = DEPTH; i < (1 << ADDR_W); i++) t_write(i, '1, 1'b0);
      for (int i = 0; i < DEPTH; i++) t_read(i, ref_mem[i]);
    end
    // Random traffic.
    for (int i = 0; i < 2000; i++) begin
      t_write($urandom_range(DEPTH - 1), DATA_W'($urandom), 1'b0);
      begin
        automatic int a = $urandom_range(DEPTH - 1);
        t_read(a, ref_mem[a]);
      end
    end
    if (n_err == 0) $display("PASS depth %0d width %0d, %0d checks", DEPTH, DATA_W, n_chk);
    else            $display("FAIL depth %0d width %0d, %0d errors of %0d", DEPTH, DATA_W, n_err, n_chk);
    $finish;
  end
endmodule
