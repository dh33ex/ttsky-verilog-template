/*
 * i2c_wrapper.v
 * 
 * Copyright 2025 dh33ex <dh33ex@riseup.net>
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


module i2c(
	input i_rst_n,
	input i_scl,
	input i_sda,
	output o_sda
);
	/* target address */
	parameter [6:0] I2C_ADDR = 7'h50;

	/* FSM memory */
	parameter [2:0] FSM_IDLE    = 3'd0,
					FSM_ADDRESS = 3'd1,
					FSM_INDEX   = 3'd2,
					FSM_TXBYTE  = 3'd3,
					FSM_RXBYTE  = 3'd4;
	reg [2:0] state;

	/* counter */
	reg [3:0] counter;
	wire ack_bit, addr_cmp, last_bit, rw_bit;

	/* input shift register */
	reg [7:0] i_shift_reg;

	/* output shift register */
	reg [7:0] o_shift_reg;

	/* actuall memory */
	reg [7:0] memory[0:23];
	reg des_enable, des_encrypt;
	reg [7:0] reg_index;

	/* start detection */
	reg start_sig;
	reg start_dly;
	wire start_rst;


	/* sda */
	reg sda_drive;
	assign o_sda = (~sda_drive & i_rst_n);


	/* input shift register */
	always @(posedge i_scl or negedge i_rst_n) begin
		if (!i_rst_n) begin
			i_shift_reg <= 8'd0;
		end else begin
			if (!ack_bit) begin
				i_shift_reg <= {i_shift_reg[6:0], i_sda};
			end
		end
	end


	/* counter */
	always @(negedge i_scl) begin
		if (start_sig || ack_bit) begin
			counter <= 4'd0;
		end else begin
			counter <= counter + 4'd1;
		end
	end

	assign ack_bit  = (counter == 4'd8);
	assign last_bit = (counter == 4'd7);
	assign addr_cmp = (i_shift_reg[7:1] == I2C_ADDR);
	assign rw_bit   = i_shift_reg[0];


	/* DES */
	wire [0:63] des_result;
	des_block des(
		.i_clk(i_scl),
		.i_rst(~(des_enable && i_rst_n)),
		.i_data({memory[15], memory[14], memory[13], memory[12], memory[11], memory[10], memory[9], memory[8]}),
		.i_key({memory[23], memory[22], memory[21], memory[20], memory[19], memory[18], memory[17], memory[16]}),
		.i_decrypt(des_encrypt),
		.o_data(des_result)
	);


	/* actuall memory */
	always @ (negedge i_scl) begin
		if ((state == FSM_RXBYTE) && ack_bit) begin /* write data to memory on ACK bit */
			if (reg_index == 8'd24) begin
				des_encrypt <= i_shift_reg[0];
				des_enable <= i_shift_reg[1];
			end else if (reg_index >= 8'd8 && reg_index <= 8'd23) begin
				memory[reg_index[4:0]] <= i_shift_reg;
			end
		end
	end


	/* output shift register */
	always @ (negedge i_scl) begin   
		if (ack_bit) begin
			case (reg_index)
				8'd0:    o_shift_reg <= des_result[56:63];
				8'd0:    o_shift_reg <= des_result[56:63];
				8'd1:    o_shift_reg <= des_result[48:55];
				8'd2:    o_shift_reg <= des_result[40:47];
				8'd3:    o_shift_reg <= des_result[32:39];
				8'd4:    o_shift_reg <= des_result[24:31];
				8'd5:    o_shift_reg <= des_result[16:23];
				8'd6:    o_shift_reg <= des_result[8:15];
				8'd7:    o_shift_reg <= des_result[0:7];
				8'd24:   o_shift_reg <= {6'b0, des_enable, des_encrypt};
				default: o_shift_reg <= memory[reg_index[4:0]];
			endcase
		end else begin
			o_shift_reg <= {o_shift_reg[6:0], 1'b0};
		end
	end


	/* register index save */
	always @(negedge i_scl or negedge i_rst_n) begin
		if (!i_rst_n) begin
			reg_index <= 8'h00;
		end else if (ack_bit && (state == FSM_INDEX)) begin
			reg_index <= i_shift_reg;
        end
	end


	/* start detection */
	always @ (posedge start_rst or negedge i_sda) begin
        if (start_rst) begin
			start_sig <= 1'b0;
        end else begin
			start_sig <= i_scl;
		end
	end

	always @ (posedge i_scl or negedge i_rst_n) begin
		if (!i_rst_n) begin
			start_dly <= 1'b0;
		end else begin
			start_dly <= start_sig;
		end
	end

	assign start_rst = ~i_rst_n | start_dly;


	/* FSM next state logic */
	always @ (negedge i_scl or negedge i_rst_n) begin
		if (!i_rst_n)
			state <= FSM_IDLE;
		else if (start_sig)
			state <= FSM_ADDRESS;
		else if (ack_bit) begin
			case (state)
				FSM_IDLE    :                state <= FSM_IDLE;
				FSM_ADDRESS : if (!addr_cmp) state <= FSM_IDLE;
				              else           state <= (rw_bit ? FSM_TXBYTE : FSM_INDEX);
				FSM_INDEX   :                state <= FSM_RXBYTE;
				FSM_TXBYTE  :                state <= FSM_IDLE;
				FSM_RXBYTE  :                state <= FSM_IDLE;
				default     :                state <= 3'bxxx;
			endcase
		end
	end

	/* FSM output logic */
	always @(*) begin
		case (state)
			FSM_IDLE    : sda_drive = 1'b1;                             /* always input mode */
			FSM_ADDRESS : sda_drive = (ack_bit ? !addr_cmp : 1'b1);     /* if it ACK time, send it according to address match; otherwise input mode */
			FSM_INDEX   : sda_drive = (!ack_bit);                       /* if it ACK time, send always ACK; otherwise input mode */
			FSM_TXBYTE  : sda_drive = (ack_bit ? 1'b1 : o_shift_reg[7]);/* if it ACK time, input mode; otherwise send bit */
			FSM_RXBYTE  : sda_drive = (!ack_bit);                       /* if it ACK time, send always ACK; otherwise input mode */
			default     : sda_drive = 1'bx;
		endcase
	end

endmodule
