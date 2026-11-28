/*
 * permutations.v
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

module initial_permutation(
	input  [0:63] i_block,
	output [0:63] o_block
);

	parameter INVERSE = 0;

generate
if (INVERSE) begin
	assign o_block = {
        i_block[39], i_block[7], i_block[47], i_block[15], i_block[55], i_block[23], i_block[63], i_block[31],
		i_block[38], i_block[6], i_block[46], i_block[14], i_block[54], i_block[22], i_block[62], i_block[30],
		i_block[37], i_block[5], i_block[45], i_block[13], i_block[53], i_block[21], i_block[61], i_block[29],
		i_block[36], i_block[4], i_block[44], i_block[12], i_block[52], i_block[20], i_block[60], i_block[28],
		i_block[35], i_block[3], i_block[43], i_block[11], i_block[51], i_block[19], i_block[59], i_block[27],
		i_block[34], i_block[2], i_block[42], i_block[10], i_block[50], i_block[18], i_block[58], i_block[26],
		i_block[33], i_block[1], i_block[41], i_block[9],  i_block[49], i_block[17], i_block[57], i_block[25],
		i_block[32], i_block[0], i_block[40], i_block[8],  i_block[48], i_block[16], i_block[56], i_block[24]
    };
end else begin
	assign o_block = {
		i_block[57], i_block[49], i_block[41], i_block[33], i_block[25], i_block[17], i_block[9],  i_block[1],
		i_block[59], i_block[51], i_block[43], i_block[35], i_block[27], i_block[19], i_block[11], i_block[3],
		i_block[61], i_block[53], i_block[45], i_block[37], i_block[29], i_block[21], i_block[13], i_block[5],
		i_block[63], i_block[55], i_block[47], i_block[39], i_block[31], i_block[23], i_block[15], i_block[7],
		i_block[56], i_block[48], i_block[40], i_block[32], i_block[24], i_block[16], i_block[8],  i_block[0],
		i_block[58], i_block[50], i_block[42], i_block[34], i_block[26], i_block[18], i_block[10], i_block[2],
		i_block[60], i_block[52], i_block[44], i_block[36], i_block[28], i_block[20], i_block[12], i_block[4],
		i_block[62], i_block[54], i_block[46], i_block[38], i_block[30], i_block[22], i_block[14], i_block[6]
	};
end
endgenerate

endmodule



module key_permutation(
	input  [0:63] i_key,
	output [0:55] o_key
);

	assign o_key = {i_key[56], i_key[48], i_key[40], i_key[32], i_key[24], i_key[16], i_key[8],  i_key[0],
	                i_key[57], i_key[49], i_key[41], i_key[33], i_key[25], i_key[17], i_key[9],  i_key[1],
	                i_key[58], i_key[50], i_key[42], i_key[34], i_key[26], i_key[18], i_key[10], i_key[2],
	                i_key[59], i_key[51], i_key[43], i_key[35], i_key[62], i_key[54], i_key[46], i_key[38],
	                i_key[30], i_key[22], i_key[14], i_key[6],  i_key[61], i_key[53], i_key[45], i_key[37],
	                i_key[29], i_key[21], i_key[13], i_key[5],  i_key[60], i_key[52], i_key[44], i_key[36],
	                i_key[28], i_key[20], i_key[12], i_key[4],  i_key[27], i_key[19], i_key[11], i_key[3]
	};

endmodule



module compresion_permutation(
	input  [0:55] i_subkey,
	output [0:47] o_subkey
);

	assign o_subkey = {i_subkey[13], i_subkey[16], i_subkey[10], i_subkey[23], i_subkey[0],  i_subkey[4],  i_subkey[2],  i_subkey[27],
	                   i_subkey[14], i_subkey[5],  i_subkey[20], i_subkey[9],  i_subkey[22], i_subkey[18], i_subkey[11], i_subkey[3],
	                   i_subkey[25], i_subkey[7],  i_subkey[15], i_subkey[6],  i_subkey[26], i_subkey[19], i_subkey[12], i_subkey[1],
	                   i_subkey[40], i_subkey[51], i_subkey[30], i_subkey[36], i_subkey[46], i_subkey[54], i_subkey[29], i_subkey[39],
	                   i_subkey[50], i_subkey[44], i_subkey[32], i_subkey[47], i_subkey[43], i_subkey[48], i_subkey[38], i_subkey[55],
	                   i_subkey[33], i_subkey[52], i_subkey[45], i_subkey[41], i_subkey[49], i_subkey[35], i_subkey[28], i_subkey[31]
    };

endmodule



module expansion_permutation(
	input  [0:31] i_right,
	output [0:47] o_right
);

	assign o_right = {i_right[31], i_right[0:4], i_right[3:8], i_right[7:12], i_right[11:16], i_right[15:20], i_right[19:24], i_right[23:28], i_right[27:31], i_right[0]};

endmodule



module pbox_permutation(
	input  [0:31] i_data,
	output [0:31] o_pdata
);

	assign o_pdata = {i_data[15], i_data[6],  i_data[19], i_data[20], i_data[28], i_data[11], i_data[27], i_data[16],
	                 i_data[0],  i_data[14], i_data[22], i_data[25], i_data[4],  i_data[17], i_data[30], i_data[9],
	                 i_data[1],  i_data[7],  i_data[23], i_data[13], i_data[31], i_data[26], i_data[2],  i_data[8],
	                 i_data[18], i_data[12], i_data[29], i_data[5],  i_data[21], i_data[10], i_data[3],  i_data[24]
	};

endmodule
