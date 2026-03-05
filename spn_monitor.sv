class spn_monitor extends uvm_monitor;
  `uvm_component_utils(spn_monitor)

  // Virtual interface
  virtual spn_if              vif;
  // Analysis port to send transactions to the scoreboard
  uvm_analysis_port#(spn_txn) ap;

  // Keep track of last cycle’s valid to catch rising edge
  bit [1:0] prev_valid;

  // Constructor: set up the analysis port and init prev_valid
  function new(string name = "spn_monitor", uvm_component parent = null);
    super.new(name, parent);
    ap = new("ap", this);
    prev_valid = 2'b00;  
  endfunction

  // Build phase: grab the virtual interface
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual spn_if)::get(this, "", "vif", vif)) begin
      `uvm_fatal("NOVIF","Virtual interface not set for monitor")
    end
  endfunction

  // Run phase: sample DUT outputs on the valid rising edge
  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      // wait for next clock tick
      @(posedge vif.clk);

      // if valid just went from 00 to nonzero, capture values
      if (prev_valid == 2'b00 && vif.cb_monitor.vaild != 2'b00) begin

        // create transaction to hold observed data
        spn_txn txn;
        txn = spn_txn::type_id::create("observed_txn");

        // read all inputs & outputs through clocking block
        txn.opcode         = vif.cb_monitor.opcode;
        txn.data_in        = vif.cb_monitor.data_in;
        txn.key            = vif.cb_monitor.key;
        txn.expected_out   = vif.cb_monitor.data_out;
        txn.expected_valid = vif.cb_monitor.vaild;

        // print debug info
        `uvm_info("MON",
          $sformatf("Monitored: op=%0b in=%h key=%h ? out=%h valid=%0b",
                    txn.opcode, txn.data_in, txn.key,
                    txn.expected_out, txn.expected_valid),
          UVM_LOW
        );

        // send to scoreboard for comparison
        ap.write(txn);
      end

      // remember current valid for next cycle’s edge detect
      prev_valid = vif.cb_monitor.vaild;
    end
  endtask : run_phase

endclass : spn_monitor
