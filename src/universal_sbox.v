/*
 * universal_sbox.v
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

module universal_sbox(
	input      [0:5] i_data,
	output     [0:3] o_sdata
);

	parameter  [0:2] BOX_N = 0;

	wire [0:5] index;
	assign index = {i_data[0], i_data[5], i_data[1:4]};

	reg [0:3] s_boxs [0:63];
generate
case (BOX_N)
	0: initial $readmemh("sboxs1.hex", s_boxs);
	1: initial $readmemh("sboxs2.hex", s_boxs);
	2: initial $readmemh("sboxs3.hex", s_boxs);
	3: initial $readmemh("sboxs4.hex", s_boxs);
	4: initial $readmemh("sboxs5.hex", s_boxs);
	5: initial $readmemh("sboxs6.hex", s_boxs);
	6: initial $readmemh("sboxs7.hex", s_boxs);
	7: initial $readmemh("sboxs8.hex", s_boxs);
endcase
endgenerate

	assign o_sdata = s_boxs[index];

endmodule
