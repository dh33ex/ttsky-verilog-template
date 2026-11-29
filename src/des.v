/*
 * des.v
 * 
 * Copyright 2026 dh33ex <dh33ex@riseup.net>
 * 
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston,
 * MA 02110-1301, USA or see <http://www.gnu.org/licenses/>.
 *
 *
 */

module des_block(
	input         i_clk,
	input         i_rst,

	input  [0:63] i_data,
	input  [0:63] i_key,
	input         i_decrypt,

	output        o_rdy,
	output [0:63] o_data
);

	/* get key without CRC bit's */
	wire [0:55] clean_key;
	key_permutation key56bit(
		.i_key(i_key),
		.o_key(clean_key)
	);

	wire [0:63] round_data_init;

	reg [0:63] round_data;
	reg [0:55] round_key;

	wire [0:63] round_data_out;
	wire [0:55] round_key_out;

	reg [0:4] st_cnt;

	always @(posedge i_clk or posedge i_rst) begin
		if (i_rst) begin
			st_cnt <= 5'd0;
		end else if (st_cnt != 5'd17) begin
			st_cnt <= st_cnt + 5'd1;
		end
	end

	always @(posedge i_clk) begin
		if (st_cnt == 5'd0) begin
			round_data <= round_data_init;
			round_key <= clean_key;
		end else if (st_cnt != 5'd17) begin
			round_key <= round_key_out;
			round_data <= round_data_out;
		end
	end

	assign o_rdy = (st_cnt == 5'd17);

	initial_permutation #(.INVERSE(1'b0)) ip_start(
		.i_block(i_data),
		.o_block(round_data_init)
	);

	one_round round(
		.i_lh_data(round_data[0:31]),
		.i_rh_data(round_data[32:63]),
		.i_key(round_key),
		.i_decrypt(i_decrypt),
		.i_round_n((st_cnt == 5'd17 ? 4'd15 : st_cnt-4'd1)),
		.o_lh_data(round_data_out[0:31]),
		.o_rh_data(round_data_out[32:63]),
		.o_key(round_key_out)
	);

	initial_permutation #(.INVERSE(1'b1)) ip_final(
		.i_block({round_data[32:63], round_data[0:31]}),
		.o_block(o_data)
	);

endmodule






module one_round(
	input  [0:31] i_lh_data,
	input  [0:31] i_rh_data,
	input  [0:55] i_key,

	input  [0:3]  i_round_n,
	input         i_decrypt, /* 0 - encrypt; 1 - decrypt */

	output [0:31] o_lh_data,
	output [0:31] o_rh_data,
	output [0:55] o_key
);

	/* Choose shift for key based on round number */
	wire single_shift_round = (i_round_n == 4'd0) ||
	                          (i_round_n == 4'd1) ||
	                          (i_round_n == 4'd8) ||
	                          (i_round_n == 4'd15);

	wire [1:0] shift = (i_decrypt && (i_round_n == 4'd0)) ? 2'd0 :
	                   (single_shift_round ? 2'd1 : 2'd2);

	/*
	 * Key shifting, compressing and outputing
	 */
	wire [0:27] rh_key, lh_key;
	wire [0:47] round_subkey;

	key_shift right_half(
		.i_key_half(i_key[28:55]),
		.i_shift(shift),
		.i_dir(i_decrypt),
		.o_key_half(rh_key)
	);

	key_shift left_half(
		.i_key_half(i_key[0:27]),
		.i_shift(shift),
		.i_dir(i_decrypt),
		.o_key_half(lh_key)
	);

	/* Compression permutation */
	compresion_permutation key2subkey(
		.i_subkey({lh_key, rh_key}),
		.o_subkey(round_subkey)
	);

	/* Next subkey is concatinated shifted halfs of current subkey */
	assign o_key = {lh_key, rh_key};


	/*
	 * Left half on the round is previous right half
	 */
	assign o_lh_data = i_rh_data;


	/*
	 * Righ half manipulation
	 */

	/* Expansion permutation */
	wire [0:47] exp_rh;

	expansion_permutation expansion_permutation(
		.i_right(i_rh_data),
		.o_right(exp_rh)
	);

	/* XOR with key */
	wire [0:47] xor_w_sk;
	assign xor_w_sk = round_subkey ^ exp_rh;

	/* Feed into S-box */
	wire [0:31] sbox_out;

	genvar boxN;
	generate
		for (boxN = 7; boxN >= 0; boxN = boxN - 1) begin : SBOX_LOOP
			universal_sbox #(.BOX_N(boxN)) sbox(
				.i_data(xor_w_sk[(boxN*6):(boxN*6+5)]),
				.o_sdata(sbox_out[(boxN*4):(boxN*4+3)])
			);
		end
	endgenerate

	/* Next is P-box permutation */
	wire [0:31] pbox_out;

	pbox_permutation pbox(
		.i_data(sbox_out),
		.o_pdata(pbox_out)
	);

	/* XOR with left part and pass to out */
	assign o_rh_data = pbox_out ^ i_lh_data;

endmodule
