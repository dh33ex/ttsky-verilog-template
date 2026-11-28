/*
 * Copyright (c) 2026 dh33ex
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

`default_nettype none

module tt_um_i2c_des (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

	assign uio_out[0] = 1'b0; /* open-drain line, when output - always 0 */

	i2c i2c_inst(
		.i_rst_n(rst_n),
		.i_scl(ui_in[0]),
		.i_sda(uio_in[0]),
		.o_sda(uio_oe[0])
	);

	assign uio_oe[7:1] = 7'd0;
	assign uio_out[7:1] = 7'd0;
	assign uo_out[7:0] = 7'd0;

  // List all unused inputs to prevent warnings
  wire _unused = &{ui_in[7:1], uio_in[7:1], ena, clk, 1'b0};

endmodule
