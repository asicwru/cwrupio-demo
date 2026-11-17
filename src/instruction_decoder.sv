module instruction_decoder (
    input logic [cwrupio_pkg::INSTRUCTION_WIDTH-1:0] instruction,
    output cwrupio_pkg::opcode_t opcode,
    output logic [cwrupio_pkg::PIN_WIDTH-1:0] pin_select,
    output logic pin_value,
    output logic [11:0] wait_cycles,
    output logic [cwrupio_pkg::DATA_WIDTH-1:0] count_value,
    output logic [cwrupio_pkg::BRANCH_WIDTH-1:0] branch_target
);

    assign opcode = cwrupio_pkg::opcode_t'(instruction[15:12]);
    assign pin_select = instruction[11:7];
    assign pin_value = instruction[6];
    assign wait_cycles = instruction[11:0];
    assign count_value = instruction[7:0];
    assign branch_target = instruction[5:0];

endmodule
