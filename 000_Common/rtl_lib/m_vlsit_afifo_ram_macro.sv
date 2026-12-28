/*
 * Project      : VLSIT Common RTL library
 * Author       : Nguyen Quan and Claude Sonnet 5.5 (user)
 * AI Flow      : VLSIT RTL Generator AI Automation Flow
 * AI Flow Page : https://github.com/nguyenquanicd/VLSIT_RTL_Generator_AI_Model
 * Date         : 2026-10-22
 * Description  : Wrapper of the library SRAM (one write port, one read port) of the asynchronous
 *                Gray FIFO. It instantiates the macro VLSIT_CELL_SRAM_1W1R (pins CLKW, WEB, AW, DW,
 *                BWEB, CLKR, REB, AR, QR) and nothing else, in every flow and for simulation as
 *                well as synthesis (DEC-043). The real macro is mapped in the body of this wrapper.
 *                Read latency is one read-clock cycle. The write enable and the read enable of the
 *                macro are active-low, and the whole word is written (BWEB tied to 0).
 *                PARA_AFIFO_DEPTH may be any number of words from 2. For a power of 2 the macro
 *                has the full address range; for another depth the macro gets the exact number of
 *                words (NUM_WORDS), so no word is wasted. The user of the wrapper shall not
 *                access an address of PARA_AFIFO_DEPTH or above. A Gray-pointer FIFO still needs
 *                a power of 2.
 */
`timescale 1ns/1ps

module m_vlsit_afifo_ram_macro #(
  // Parameter Description: number of entries of the macro. Sets the address width.
  // Parameter values: any integer of 2 or more; default is 8.
  // Parameter unit: count
  parameter logic [31:0] PARA_AFIFO_DEPTH = 8,
  // Parameter Description: data width of the macro.
  // Parameter values: 1 or more; default is 32.
  // Parameter unit: bit
  parameter logic [31:0] PARA_AFIFO_DATA_W = 32,
  localparam logic [31:0] LPARA_ADDR_W = $clog2(PARA_AFIFO_DEPTH),
  localparam logic [31:0] LPARA_DEPTH_POW2_REM = PARA_AFIFO_DEPTH & (PARA_AFIFO_DEPTH - 32'd1)
) (
  // Write port
  input  wire                          i_clk_wr,
  input  wire                          i_wr_en_n,
  input  wire  [LPARA_ADDR_W-1:0]      i_wr_addr,
  input  wire  [PARA_AFIFO_DATA_W-1:0] i_wr_data,

  // Read port
  input  wire                          i_clk_rd,
  input  wire                          i_rd_en_n,
  input  wire  [LPARA_ADDR_W-1:0]      i_rd_addr,
  output logic [PARA_AFIFO_DATA_W-1:0] o_rd_data
);

  // Macro instance: the whole word is written (BWEB tied to 0, active-low bit write enable).
  if (LPARA_DEPTH_POW2_REM == 32'd0) begin : gen_pow2
    // Power of 2: a macro without the parameter NUM_WORDS can be mapped here.
    VLSIT_CELL_SRAM_1W1R #(
      .ADDR_W (LPARA_ADDR_W),
      .DATA_W (PARA_AFIFO_DATA_W)
    ) u_dont_touch_sram (
      .CLKW (i_clk_wr),
      .WEB  (i_wr_en_n),
      .AW   (i_wr_addr),
      .DW   (i_wr_data),
      .BWEB ({PARA_AFIFO_DATA_W{1'b0}}),
      .CLKR (i_clk_rd),
      .REB  (i_rd_en_n),
      .AR   (i_rd_addr),
      .QR   (o_rd_data)
    );
  end else begin : gen_exact
    // Exact number of words, less than the address range.
    VLSIT_CELL_SRAM_1W1R #(
      .ADDR_W    (LPARA_ADDR_W),
      .DATA_W    (PARA_AFIFO_DATA_W),
      .NUM_WORDS (PARA_AFIFO_DEPTH)
    ) u_dont_touch_sram (
      .CLKW (i_clk_wr),
      .WEB  (i_wr_en_n),
      .AW   (i_wr_addr),
      .DW   (i_wr_data),
      .BWEB ({PARA_AFIFO_DATA_W{1'b0}}),
      .CLKR (i_clk_rd),
      .REB  (i_rd_en_n),
      .AR   (i_rd_addr),
      .QR   (o_rd_data)
    );
  end

endmodule
