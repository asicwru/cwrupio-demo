module pin_control (
    input logic clk,
    input logic rst_n,

    // sequencer
    input logic pin_set, // SET pin, value
    input logic pin_out_bit, // OUT_BIT pin

    // instruction decoder
    input logic [cwrupio_pkg::PIN_WIDTH-1:0] pin_select, // logical pin 0-23
    input logic pin_value,

    // tx/rx shift registers
    input logic tx_bit, // tx_reg[7]
    output logic sample_bit, // to rx_shift_reg serial input

    // host interface
    input logic [7:0] uio_dir, // 1 = output, 0 = input (uio pins only)

    // pads
    input logic [7:0] uio_in, // pins 0-7
    output logic [7:0] uio_out,
    output logic [7:0] uio_oe,
    input logic [7:0] ui_in, // pins 8-15, input only
    output logic [7:0] uo_out // pins 16-23, output only
);

    logic out_write; // SET or OUT_BIT
    logic out_value;
    logic [2:0] bit_index; // pin number inside its group of 8

    assign out_write = pin_set || pin_out_bit;
    assign out_value = pin_set ? pin_value : tx_bit;
    assign bit_index = pin_select[2:0];

    // output registers: uio pins 0-7 and uo pins 16-23
    // the sequencer faults on illegal pins, so pins 8-15 are never written
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            uio_out <= '0;
            uo_out <= '0;
        end 
        else if (out_write) begin
            if (pin_select < cwrupio_pkg::UI_BASE) begin
                uio_out[bit_index] <= out_value;
            end 
            else if (pin_select >= cwrupio_pkg::UO_BASE) begin
                uo_out[bit_index] <= out_value;
            end
        end
    end

    // output enable comes from the host direction register
    assign uio_oe = uio_dir;

    // 2-flop synchronizer on every input pin (uio and ui)
    logic [15:0] in_sync_1;
    logic [15:0] in_sync_2;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            in_sync_1 <= '0;
            in_sync_2 <= '0;
        end 
        else begin
            in_sync_1 <= {ui_in, uio_in};
            in_sync_2 <= in_sync_1;
        end
    end

    // SAMPLE reads the synchronized value of the selected pin (pins 0-15)
    assign sample_bit = in_sync_2[pin_select[3:0]];

endmodule
