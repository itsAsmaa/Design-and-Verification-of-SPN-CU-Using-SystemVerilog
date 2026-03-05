class spn_agent extends uvm_agent;
  `uvm_component_utils(spn_agent)

  // Sequencer: holds and arbitrates transactions for the driver
  spn_sequencer seqr;
  // Driver: drives transactions onto the DUT interface
  spn_driver    drv;
  // Monitor: samples DUT responses and forwards to scoreboard
  spn_monitor   mon;

  // Constructor
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  // Build phase: instantiate sub-components
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seqr = spn_sequencer::type_id::create("seqr", this);
    drv  = spn_driver    ::type_id::create("drv",  this);
    mon  = spn_monitor   ::type_id::create("mon",  this);
  endfunction

  // Connect phase: wire up the sequencer?driver FIFO
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    // Connect driver’s seq_item_port to sequencer’s export
    drv.seq_item_port.connect(seqr.seq_item_export);
  endfunction

endclass : spn_agent
