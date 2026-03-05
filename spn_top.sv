import uvm_pkg::*;  
module tb_top;
  // 1) Physical interface instance
  logic        clk, reset;
  spn_if       if0 (.clk(clk), .reset(reset));

  // 2) DUT instantiation
  spn_cu dut (
    .clk      (clk),
    .reset    (reset),
    .opcode   (if0.opcode),
    .data_in  (if0.data_in),
    .key      (if0.key),
    .data_out (if0.data_out),
    .vaild    (if0.vaild)
  );

  // Clock generator
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  // Reset generator
  initial begin
    reset = 0;
    #20;
    reset = 1;
  end

  // Waveform dump
  initial begin
    $dumpfile("spn_wave.vcd");     
    $dumpvars(0, tb_top);        
  end

  // UVM test startup
  initial begin
    // Tell UVM components where to find the virtual interface
    // null+"*" means any component, look up "vif", and give it if0
    uvm_config_db#(virtual spn_if)::set(null, "*", "vif", if0);

    // Launch the UVM test named "spn_test"
    run_test("spn_test");
  end

endmodule : tb_top
