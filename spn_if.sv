interface spn_if(input logic clk, reset);
  // DUT inputs
  logic [1:0]  opcode;    // operation code: 00=NOP, 01=ENC, 10=DEC, 11=INV
  logic [15:0] data_in;   // plaintext or ciphertext input
  logic [31:0] key;       // 32-bit key for SPN

  // DUT outputs
  logic [15:0] data_out;  // resulting ciphertext or plaintext
  logic [1:0]  vaild;     // valid flag: echoes opcode on output

  // Clocking block for driver: drives inputs, samples outputs
  clocking cb_driver @(posedge clk);
    default input #1 output #1;
    // in driver: we drive opcode, data_in, key
    output opcode, data_in, key;
    // in driver: we sample data_out and vaild if needed
    input  data_out, vaild;
  endclocking

  // Clocking block for monitor: only samples DUT signals
  clocking cb_monitor @(posedge clk);
    default input #1 output #1;
    // monitor reads all DUT signals
    input  opcode, data_in, key;
    input  data_out, vaild;
  endclocking

  // Modport for driver component
  modport drv_mp (
    clocking cb_driver,  // use driver clocking block
    input clk, reset     // also see clock & reset
  );

  // Modport for monitor component
  modport mon_mp (
    clocking cb_monitor, // use monitor clocking block
    input clk, reset
  );

endinterface : spn_if
