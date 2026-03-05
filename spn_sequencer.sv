// Sequencer: arbitrates and forwards transactions to the driver
class spn_sequencer extends uvm_sequencer#(spn_txn);
  `uvm_component_utils(spn_sequencer)

  // Constructor: standard UVM pattern
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

endclass : spn_sequencer
