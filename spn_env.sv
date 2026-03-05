class spn_env extends uvm_env;
  `uvm_component_utils(spn_env)

  // Agent: contains the sequencer, driver, and monitor
  spn_agent       agent;
  // Scoreboard: compares DUT vs. reference outputs
  spn_scoreboard  sb;

  // Constructor: standard UVM pattern
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  // Build phase: instantiate agent and scoreboard
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create the agent under this env
    agent = spn_agent      ::type_id::create("agent", this);
    // Create the scoreboard under this env
    sb    = spn_scoreboard ::type_id::create("sb",    this);
  endfunction

  // Connect phase: wire up analysis ports
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    // Connect monitor’s analysis port to scoreboard’s analysis imp
    agent.mon.ap.connect(sb.sb_port);
  endfunction

endclass : spn_env
