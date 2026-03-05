class spn_test extends uvm_test;
  `uvm_component_utils(spn_test)

  // Testbench environment and all sequence handles
  spn_env             env;
  spn_basic_enc_seq   basic_enc_seq;   // known-value encrypt test
  spn_basic_dec_seq   basic_dec_seq;   // known-value decrypt test
  spn_noop_seq        noop_seq;        // NOP (opcode 00) test
  spn_enc_seq         enc_seq;         // random encrypt tests
  spn_dec_seq         dec_seq;         // random decrypt tests
  spn_invalid_seq     invalid_seq;     // invalid-opcode (11) test
  spn_golden_seq      golden_seq;      // golden-reference sweep
  spn_corner_seq      corner_seq;      // corner-case coverage

  // Constructor: standard UVM pattern
  function new(string name = "spn_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Build phase: create environment and all sequences
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    // 1) Instantiate the top-level environment
    env           = spn_env         ::type_id::create("env",           this);
    // 2) Instantiate each sequence once
    basic_enc_seq = spn_basic_enc_seq::type_id::create("basic_enc_seq", this);
    basic_dec_seq = spn_basic_dec_seq::type_id::create("basic_dec_seq", this);
    noop_seq      = spn_noop_seq    ::type_id::create("noop_seq",      this);
    enc_seq       = spn_enc_seq     ::type_id::create("enc_seq",       this);
    dec_seq       = spn_dec_seq     ::type_id::create("dec_seq",       this);
    invalid_seq   = spn_invalid_seq ::type_id::create("invalid_seq",   this);
    golden_seq    = spn_golden_seq  ::type_id::create("golden_seq",    this);
    corner_seq    = spn_corner_seq  ::type_id::create("corner_seq",    this);
  endfunction

  // Print UVM hierarchy for debug
  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction

  // Run phase: chain all sequences under one objection
  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);

    // 1) Basic encrypt
    `uvm_info("TEST", "Starting basic_enc_seq", UVM_MEDIUM)
    basic_enc_seq.start(env.agent.seqr);
    `uvm_info("TEST", "Completed basic_enc_seq", UVM_MEDIUM)

    // 2) Basic decrypt
    `uvm_info("TEST", "Starting basic_dec_seq", UVM_MEDIUM)
    basic_dec_seq.start(env.agent.seqr);
    `uvm_info("TEST", "Completed basic_dec_seq", UVM_MEDIUM)

    // 3) NOP
    `uvm_info("TEST", "Starting noop_seq", UVM_MEDIUM)
    noop_seq.start(env.agent.seqr);
    `uvm_info("TEST", "Completed noop_seq", UVM_MEDIUM)

    // 4) Random encrypt
    `uvm_info("TEST", "Starting enc_seq", UVM_MEDIUM)
    enc_seq.start(env.agent.seqr);
    `uvm_info("TEST", "Completed enc_seq", UVM_MEDIUM)

    // 5) Random decrypt
    `uvm_info("TEST", "Starting dec_seq", UVM_MEDIUM)
    dec_seq.start(env.agent.seqr);
    `uvm_info("TEST", "Completed dec_seq", UVM_MEDIUM)

    // 6) Invalid opcode
    `uvm_info("TEST", "Starting invalid_seq", UVM_MEDIUM)
    invalid_seq.start(env.agent.seqr);
    `uvm_info("TEST", "Completed invalid_seq", UVM_MEDIUM)

    // 7) Golden-reference sweep
    `uvm_info("TEST", "Starting golden_seq", UVM_MEDIUM)
    golden_seq.start(env.agent.seqr);
    `uvm_info("TEST", "Completed golden_seq", UVM_MEDIUM)

    // 8) Corner-case coverage
    `uvm_info("TEST", "Starting corner_seq", UVM_MEDIUM)
    corner_seq.start(env.agent.seqr);
    `uvm_info("TEST", "Completed corner_seq", UVM_MEDIUM)

    // Drop objection to end the test
    phase.drop_objection(this);
  endtask : run_phase

endclass : spn_test
