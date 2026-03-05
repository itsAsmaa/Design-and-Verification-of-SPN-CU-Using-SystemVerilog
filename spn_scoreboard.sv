class spn_scoreboard extends uvm_component;
  `uvm_component_utils(spn_scoreboard)

  // Analysis port: receives transactions from the monitor
  uvm_analysis_imp#(spn_txn, spn_scoreboard) sb_port;

  // Constructor: create the analysis port
  function new(string name, uvm_component parent);
    super.new(name, parent);
    sb_port = new("sb_port", this);
  endfunction

  // This method is called whenever the monitor sends a txn
  function void write(spn_txn txn);
    logic [15:0] ref_out;    
    logic [1:0]  ref_valid;  

    // 1) Compute reference based on opcode
    if (txn.opcode == 2'b01) begin
      // Encryption path
      ref_out   = encrypt_ref(txn.data_in, txn.key);
      ref_valid = 2'b01;
    end else if (txn.opcode == 2'b10) begin
      // Decryption path
      ref_out   = decrypt_ref(txn.data_in, txn.key);
      ref_valid = 2'b10;
    end else begin
      // NOP or invalid: we expect zero output, valid = opcode
      ref_out   = 16'h0000;
      ref_valid = txn.opcode;
    end

    // 2) Debug print: show DUT vs. REF side-by-side
    `uvm_info("SB_DBG", $sformatf(
      "SB_DBG: op=%b, in=%h, key=%h | DUT(out=%h,v=%0d) | REF(out=%h,v=%0d)",
       txn.opcode, txn.data_in, txn.key,
       txn.expected_out, txn.expected_valid,
       ref_out,          ref_valid
    ), UVM_LOW)

    // 3) Error if DUT doesn’t match our golden result
    if (txn.expected_out !== ref_out || txn.expected_valid !== ref_valid) begin
      `uvm_error("SB", $sformatf(
        "Mismatch: Got (out=%h, valid=%0d), Expected (out=%h, valid=%0d)",
         txn.expected_out, txn.expected_valid,
         ref_out,          ref_valid
      ))
    end
  endfunction

endclass : spn_scoreboard
