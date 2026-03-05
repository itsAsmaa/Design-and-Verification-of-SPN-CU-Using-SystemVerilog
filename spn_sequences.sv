//------------------------------------------------------------------------------
// 1) Basic Functionality: known-value encrypt
//   Sends a fixed plaintext/key pair and checks for expected ciphertext.
class spn_basic_enc_seq extends uvm_sequence#(spn_txn);
  `uvm_object_utils(spn_basic_enc_seq)
  function new(string name="spn_basic_enc_seq"); super.new(name); endfunction

  task body();
    // Create transaction and load known values
    spn_txn txn = spn_txn::type_id::create("basic_enc_txn");
    txn.opcode         = 2'b01;        
    txn.data_in        = 16'h1234;     
    txn.key            = 32'hDEADBEEF; 
    txn.expected_out   = 16'hBEEF;     
    txn.expected_valid = 2'b01;        
    start_item(txn);                    
    finish_item(txn);                  
  endtask : body
endclass : spn_basic_enc_seq

//------------------------------------------------------------------------------
// 2) Basic Functionality: known-value decrypt
//   Sends the fixed ciphertext/key pair and checks for original plaintext.
class spn_basic_dec_seq extends uvm_sequence#(spn_txn);
  `uvm_object_utils(spn_basic_dec_seq)
  function new(string name="spn_basic_dec_seq"); super.new(name); endfunction

  task body();
    spn_txn txn = spn_txn::type_id::create("basic_dec_txn");
    txn.opcode         = 2'b10;        
    txn.data_in        = 16'hBEEF;     
    txn.key            = 32'hDEADBEEF; 
    txn.expected_out   = 16'h1234;     
    txn.expected_valid = 2'b10;       
    start_item(txn);
    finish_item(txn);
  endtask : body
endclass : spn_basic_dec_seq

//------------------------------------------------------------------------------
// 3a) NOP (00)
//   Checks that a no-op leaves data and valid at zero.
class spn_noop_seq extends uvm_sequence#(spn_txn);
  `uvm_object_utils(spn_noop_seq)
  function new(string name="spn_noop_seq"); super.new(name); endfunction

  task body();
    spn_txn txn = spn_txn::type_id::create("noop_txn");
    txn.opcode         = 2'b00;        // no-op
    txn.data_in        = 16'h0000;     // zero input
    txn.key            = 32'h00000000; // zero key
    txn.expected_out   = 16'h0000;     // expect zero output
    txn.expected_valid = 2'b00;        // valid=00 for no-op
    start_item(txn);
    finish_item(txn);
  endtask
endclass : spn_noop_seq

//------------------------------------------------------------------------------
// 3b) Encrypt (01) – random data/key
//   Random plaintext and key, only valid bit is preset.
class spn_enc_seq extends uvm_sequence#(spn_txn);
  `uvm_object_utils(spn_enc_seq)
  function new(string name="spn_enc_seq"); super.new(name); endfunction

  task body();
    spn_txn txn = spn_txn::type_id::create("enc_txn");
    // constrain opcode to encrypt
    assert(txn.randomize() with { opcode == 2'b01; });
    txn.expected_valid = 2'b01;
    start_item(txn);
    finish_item(txn);
  endtask : body
endclass : spn_enc_seq

//------------------------------------------------------------------------------
// 3c) Decrypt (10) – random data/key
//   Random ciphertext and key, valid bit preset.
class spn_dec_seq extends uvm_sequence#(spn_txn);
  `uvm_object_utils(spn_dec_seq)
  function new(string name="spn_dec_seq"); super.new(name); endfunction

  task body();
    spn_txn txn = spn_txn::type_id::create("dec_txn");
    // constrain opcode to decrypt
    assert(txn.randomize() with { opcode == 2'b10; });
    txn.expected_valid = 2'b10;
    start_item(txn);
    finish_item(txn);
  endtask : body
endclass : spn_dec_seq

//------------------------------------------------------------------------------
// 3d) Invalid (11)
//   Sends an undefined opcode and expects valid=11, output=0.
class spn_invalid_seq extends uvm_sequence#(spn_txn);
  `uvm_object_utils(spn_invalid_seq)
  function new(string name="spn_invalid_seq"); super.new(name); endfunction

  task body();
    spn_txn txn = spn_txn::type_id::create("inv_txn");
    txn.opcode         = 2'b11;        // invalid operation
    txn.expected_out   = 16'h0000;     // expect zero
    txn.expected_valid = 2'b11;        // valid=11 indicates invalid
    start_item(txn);
    finish_item(txn);
  endtask : body
endclass : spn_invalid_seq

//------------------------------------------------------------------------------
// 4) Golden-reference checks
//   Mix of opcodes and random data; scoreboard computes expected_out.
class spn_golden_seq extends uvm_sequence#(spn_txn);
  `uvm_object_utils(spn_golden_seq)
  function new(string name="spn_golden_seq"); super.new(name); endfunction

  task body();
    spn_txn txn;
    // send 10 random transactions covering all opcodes
    for (int i = 0; i < 10; i++) begin
      txn = spn_txn::type_id::create($sformatf("golden_txn_%0d", i));
      assert(txn.randomize() with {
        opcode inside {2'b00,2'b01,2'b10,2'b11};
      });
      // set expected_valid but leave expected_out to scoreboard
      case (txn.opcode)
        2'b00: txn.expected_valid = 2'b00;
        2'b01: txn.expected_valid = 2'b01;
        2'b10: txn.expected_valid = 2'b10;
        default: txn.expected_valid = 2'b11;
      endcase
      start_item(txn);
      finish_item(txn);
    end
  endtask : body
endclass : spn_golden_seq

//------------------------------------------------------------------------------
// 5) Corner-cases sequence
//   Covers edge patterns: all-zero, all-one, alternating, single-bit, repeats.
class spn_corner_seq extends uvm_sequence#(spn_txn);
  `uvm_object_utils(spn_corner_seq)
  function new(string name="spn_corner_seq"); super.new(name); endfunction

  task body();
    spn_txn txn;
    bit [31:0] RK = 32'h12345678;  // sample key
    bit [15:0] RD = 16'hABCD;      // sample data

    // all-zero tests
    txn = spn_txn::type_id::create("cz_enc");
    txn.opcode = 2'b01; txn.data_in = 16'h0000; txn.key = RK; txn.expected_valid = 2'b01;
    start_item(txn); finish_item(txn);
    txn = spn_txn::type_id::create("cz_dec");
    txn.opcode = 2'b10; txn.data_in = 16'h0000; txn.key = RK; txn.expected_valid = 2'b10;
    start_item(txn); finish_item(txn);

    // all-one tests
    txn = spn_txn::type_id::create("co_enc");
    txn.opcode = 2'b01; txn.data_in = 16'hFFFF; txn.key = 32'hFFFFFFFF; txn.expected_valid = 2'b01;
    start_item(txn); finish_item(txn);
    txn = spn_txn::type_id::create("co_dec");
    txn.opcode = 2'b10; txn.data_in = 16'hFFFF; txn.key = 32'hFFFFFFFF; txn.expected_valid = 2'b10;
    start_item(txn); finish_item(txn);

    // alternating bits patterns
    txn = spn_txn::type_id::create("ca_enc");
    txn.opcode = 2'b01; txn.data_in = 16'hAAAA; txn.key = 32'hAAAAAAAA; txn.expected_valid = 2'b01;
    start_item(txn); finish_item(txn);
    txn = spn_txn::type_id::create("ca_dec");
    txn.opcode = 2'b10; txn.data_in = 16'h5555; txn.key = 32'h55555555; txn.expected_valid = 2'b10;
    start_item(txn); finish_item(txn);

    // single-bit set/reset tests
    txn = spn_txn::type_id::create("cs_enc");
    txn.opcode = 2'b01; txn.data_in = 16'h0001; txn.key = 32'h00000001; txn.expected_valid = 2'b01;
    start_item(txn); finish_item(txn);
    txn = spn_txn::type_id::create("cr_enc");
    txn.opcode = 2'b01; txn.data_in = 16'hFFFE; txn.key = 32'hFFFFFFFE; txn.expected_valid = 2'b01;
    start_item(txn); finish_item(txn);
    txn = spn_txn::type_id::create("cs_dec");
    txn.opcode = 2'b10; txn.data_in = 16'h0001; txn.key = 32'h00000001; txn.expected_valid = 2'b10;
    start_item(txn); finish_item(txn);
    txn = spn_txn::type_id::create("cr_dec");
    txn.opcode = 2'b10; txn.data_in = 16'hFFFE; txn.key = 32'hFFFFFFFE; txn.expected_valid = 2'b10;
    start_item(txn); finish_item(txn);

    // repeated-key, varied-data tests
    repeat (4) begin
      txn = spn_txn::type_id::create("rk_var");
      txn.opcode = ($urandom_range(1,2)==1) ? 2'b01 : 2'b10;
      assert(txn.randomize() with { data_in inside {[16'h0000:16'hFFFF]}; });
      txn.key = RK;
      txn.expected_valid = txn.opcode;
      start_item(txn); finish_item(txn);
    end

    // repeated-data, varied-key tests
    repeat (4) begin
      txn = spn_txn::type_id::create("rd_var");
      txn.opcode = ($urandom_range(1,2)==1) ? 2'b01 : 2'b10;
      assert(txn.randomize() with { key inside {[32'h00000000:32'hFFFFFFFF]}; });
      txn.data_in = RD;
      txn.expected_valid = txn.opcode;
      start_item(txn); finish_item(txn);
    end
  endtask : body

endclass : spn_corner_seq
