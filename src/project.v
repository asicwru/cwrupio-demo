/*
 * Copyright (c) 2026 ASICWRU
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

// Tiny Tapeout wrapper for CWRUPIO.
// Pin map:
//   ui_in[0]  host_sck      host link (configuration port), SPI target, mode 0
//   ui_in[1]  host_cs_n
//   ui_in[2]  host_mosi
//   uo_out[0] host_miso
// Protocol pins (logical numbers in docs/isa.md):
//   uio[7:0]    pins 0-7    bidirectional, direction from PIN_DIR
//   ui_in[7:3]  pins 11-15  inputs  (pins 8-10 = host link, reserved)
//   uo_out[7:1] pins 17-23  outputs (pin 16 = host_miso, reserved)
module tt_um_asicwru_cwrupio (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

  wire       host_miso;
  wire [7:0] core_uo_out;

  cwrupio_top u_cwrupio_top (
      .clk      (clk),
      .rst_n    (rst_n),
      .host_sck (ui_in[0]),
      .host_cs_n(ui_in[1]),
      .host_mosi(ui_in[2]),
      .host_miso(host_miso),
      .uio_in   (uio_in),
      .uio_out  (uio_out),
      .uio_oe   (uio_oe),
      .ui_in    (ui_in),
      .uo_out   (core_uo_out)
  );

  // uo_out[0] carries host_miso; logical pin 16 is reserved
  assign uo_out = {core_uo_out[7:1], host_miso};

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, core_uo_out[0], 1'b0};

endmodule
