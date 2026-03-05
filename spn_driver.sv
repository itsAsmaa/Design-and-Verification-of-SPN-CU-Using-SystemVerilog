class spn_driver extends uvm_driver#(spn_txn);
  `uvm_component_utils(spn_driver)

  // Virtual interface: gives access to DUT signals
  virtual spn_if vif;

  // Constructor: pass name and parent up to UVM
  function new(string name = "spn_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Build phase: grab the interface handle 
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual spn_if)::get(this, "", "vif", vif)) begin
      // Fatal if interface wasn’t set
      `uvm_fatal("NOVIF", "Virtual interface not set for driver")
    end
  endfunction

  // Run phase: main stimulus loop
  task run_phase(uvm_phase phase);
    super.run_phase(phase);

    forever begin
      spn_txn txn;

      // 1) Get the next transaction from the sequencer
      seq_item_port.get_next_item(txn);

      // 2) Drive opcode, data_in, and key onto the DUT’s inputs
      vif.drv_mp.cb_driver.opcode  <= txn.opcode;
      vif.drv_mp.cb_driver.data_in <= txn.data_in;
      vif.drv_mp.cb_driver.key     <= txn.key;

      `uvm_info("DRV",
        $sformatf("Sent txn: opcode=%0b, in_data=%h, key=%h",
                  txn.opcode, txn.data_in, txn.key),
        UVM_LOW
      );

      // 3) Wait one clock so DUT sees the new inputs
      @(posedge vif.clk);

      // 4) If this is encrypt (01) or decrypt (10), wait for 'valid'
      if (txn.opcode == 2'b01 || txn.opcode == 2'b10) begin
        // Stall until DUT drives valid != 0
        wait (vif.cb_monitor.vaild != 2'b00);
        `uvm_info("DRV","DUT asserted valid 'valid was 00'",UVM_LOW);

        // Wait one more clock so monitor can sample data_out/vaild
        @(posedge vif.clk);
      end

      // 5) Tell the sequencer we’re done with this item
      seq_item_port.item_done();
    end
  endtask : run_phase

endclass : spn_driver
