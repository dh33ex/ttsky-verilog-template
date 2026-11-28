/*
 * key_shift.v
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

/* left/right circular shift */

module key_shift(
	input  [0:27] i_key_half,
	input  [0:1]  i_shift,
	input         i_dir,     /* 0 - left; 1 - right */
	output [0:27] o_key_half
);

	assign o_key_half = (
		i_shift == 2'd0 ? i_key_half :
		i_dir ? ((i_shift == 2'd1) ? {i_key_half[27],   i_key_half[0:26]} : {i_key_half[26:27], i_key_half[0:25]})
			  : ((i_shift == 2'd1) ? {i_key_half[1:27], i_key_half[0]}    : {i_key_half[2:27],  i_key_half[0:1]})
	);

endmodule
