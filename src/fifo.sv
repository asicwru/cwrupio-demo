// Synchronous FIFO.
// - A write is accepted only if wr_en = 1 and the FIFO is not full.
// - A read is accepted only if rd_en = 1 and the FIFO is not empty.
// - dout is registered. It changes only on an accepted read.
//
// Ports and parameter names are fixed: the cocotb testbench (tb/fifo) uses them.
module fifo #(
    parameter int DEPTH  = 8,    // number of words stored; must be a power of two
    parameter int DWIDTH = 8     // bits per word
) (
    input  logic              clk,
    input  logic              rst_n,    // synchronous, active-low reset
    input  logic              wr_en,
    input  logic              rd_en,
    input  logic [DWIDTH-1:0] din,
    output logic [DWIDTH-1:0] dout,
    output logic              empty,
    output logic              full
);

    localparam int AW = $clog2(DEPTH);   // address bits: which of the DEPTH slots

    // Storage: DEPTH words, each DWIDTH bits wide
    logic [DWIDTH-1:0] mem [DEPTH];

    // Pointers have ONE MORE BIT than the address needs. The low AW bits pick the slot
    // (wptr[AW-1:0], rptr[AW-1:0]); the top bit flips each time the pointer wraps past the
    // end. That extra "lap" bit is what lets us tell full from empty:
    //   empty: pointers identical                    (same slot, same lap)
    //   full:  same slot but different lap bits      (writer is one whole lap ahead)
    logic [AW:0] wptr, rptr;

    always_comb begin
        if (wptr == rptr) begin
            empty = 1'b1;
        end else begin
            empty = 1'b0;
        end
    end

    always_comb begin
        if (wptr[AW-1:0] == rptr[AW-1:0] && wptr[AW] != rptr[AW]) begin
            full = 1'b1;
        end else begin
            full = 1'b0;
        end
    end

    // A write happens only if requested AND there is room; a read only if requested AND
    // there is data. Requests made when full/empty are silently ignored.
    logic do_write, do_read;
    assign do_write = wr_en && ~full;
    assign do_read = rd_en && ~empty;


    // Write side
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            wptr <= '0;
        end else if (do_write) begin
            mem[wptr[AW-1:0]] <= din;
            wptr <= wptr + 1;
        end
    end

    // Read side. dout is REGISTERED: after an accepted read, the word appears on dout
    // one clock edge later (the edge that accepts the read). dout holds its value otherwise.
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            rptr <= '0;
            dout <= '0;
        end else if (do_read) begin
            dout <= mem[rptr[AW-1:0]];
            rptr <= rptr + 1;
        end
    end

endmodule
