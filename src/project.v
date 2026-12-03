/*
 * Copyright (c) 2024 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none
`include "DinosaurGame.v"

module tt_um_ajaber_dinosaur (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);
    DinosaurGame #(.CLOCK_SPEED(8_000_000)) game (
        .clk(clk), .rst_n(rst_n), .jump(ui_in[0]), .seed(ui_in[7:4]),
        .rows(uo_out[3:0]), .columns(uo_out[7:4])
    );
    assign uio_out = 8'b0;
    assign uio_oe  = 8'b0;
    wire _unused = &{ena, uio_in, ui_in[3:1], 1'b0};
endmodule