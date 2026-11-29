/*
 * Project      : VLSIT Common RTL library
 * Author       : Nguyen Quan and Claude Sonnet 5.5 (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-11-29
 * Description  : Inferred array of the read data storage of the AXI2TLUL bridge: PARA_DEPTH words
 *                of PARA_DATA_W bits, one write port and one read port on one clock, read latency
 *                of one cycle. The read data stays unchanged until the next read. A word is read
 *                only after it was written, so the array has no reset.
 */
`timescale 1ns/1ps

module m_vlsit_axi2tlul_store_array #(
  // Parameter Description: number of words of the array (one word per read slot of the bridge).
  // Parameter values: any integer from 2 to 128; default is 16.
  // Parameter unit: count
  parameter logic [31:0] PARA_DEPTH = 16,
  // Parameter Description: width of one word of the array.
  // Parameter values: 32, 64, 128, 256, 512, or 1024; default is 32.
  // Parameter unit: bit
  parameter logic [31:0] PARA_DATA_W = 32,
  localparam logic [31:0] LPARA_ADDR_W = $clog2(PARA_DEPTH)
) (
  // Clock
  input  wire                     i_clk_main,

  // Write port
  input  wire                     i_wr_en,
  input  wire  [LPARA_ADDR_W-1:0] i_wr_addr,
  input  wire  [PARA_DATA_W-1:0]  i_wr_data,

  // Read port
  input  wire                     i_rd_en,
  input  wire  [LPARA_ADDR_W-1:0] i_rd_addr,
  output logic [PARA_DATA_W-1:0]  o_rd_data
);

  // Internal signal declarations
  logic [PARA_DATA_W-1:0] reg_mem [PARA_DEPTH];
  logic [PARA_DATA_W-1:0] reg_rd_data;

  // Write port: the word is written at the rising edge when the write enable is high.
  always_ff @(posedge i_clk_main) begin : p_ff_wr
    if (i_wr_en)
      reg_mem[i_wr_addr] <= i_wr_data;
  end

  // Read port: the registered read data takes the addressed word and holds it until the next read.
  always_ff @(posedge i_clk_main) begin : p_ff_rd
    if (i_rd_en)
      reg_rd_data <= reg_mem[i_rd_addr];
  end

  // The read data output is the registered read data.
  assign o_rd_data = reg_rd_data;

endmodule
