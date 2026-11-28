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

	reg [0:3] s_boxs [0:511];

	initial begin
		$readmemh("sboxs.hex", s_boxs);
	end

	assign o_sdata = s_boxs[BOX_N*64 + index];

endmodule
