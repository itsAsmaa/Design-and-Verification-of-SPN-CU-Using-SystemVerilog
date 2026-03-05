import uvm_pkg::*;               
`include "uvm_macros.svh"

class spn_txn extends uvm_sequence_item;
  `uvm_object_utils(spn_txn)     

  // Transaction fields
  rand bit [1:0]  opcode;        
  rand bit [15:0] data_in;       
  rand bit [31:0] key;           

  // Expected outputs 
  bit [15:0] expected_out;       
  bit [1:0]  expected_valid;  

  // Constructor
  function new(string name = "spn_txn");
    super.new(name);
  endfunction

  // do_print: custom print format when UVM prints the object
  function void do_print(uvm_printer printer);
    super.do_print(printer);
    // Print opcode, data_in, and key fields
    `uvm_info("TXN_PRINT",
      $sformatf("opcode=%0b, in_data=%h, key=%h",
                opcode, data_in, key),
      UVM_LOW
    );
  endfunction

endclass : spn_txn
