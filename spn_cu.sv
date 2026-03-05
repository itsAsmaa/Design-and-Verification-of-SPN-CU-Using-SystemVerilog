module spn_cu (
  input  logic        clk,
  input  logic        reset,
  input  logic  [1:0] opcode,      // 00=nop, 01=enc, 10=dec
  input  logic [15:0] data_in,
  input  logic [31:0] key,
  output logic [15:0] data_out,
  output logic  [1:0] vaild
);

  //-------------------------------------------------------------------------------
  // Round keys K0..K3
  //-------------------------------------------------------------------------------
  logic [15:0] K0, K1, K2, K3;
  always_comb begin
    K0 = {key[ 7: 0], key[23:16]};
    K1 =  key[15: 0];
    K2 = {key[ 7: 0], key[31:24]};
    K3 = {key[15: 8], key[31:24]};
  end

  //-------------------------------------------------------------------------------
  // S-box / inverse S-box (you can keep your loop inside apply_{inv_}sbox)
  //-------------------------------------------------------------------------------
  function logic [3:0] sbox4(input logic [3:0] x);
    case(x)
      4'b0000: return 4'b1010; // A
      4'b0001: return 4'b0101; // 5
      4'b0010: return 4'b1000; // 8
      4'b0011: return 4'b0010; // 2
      4'b0100: return 4'b0110; // 6
      4'b0101: return 4'b1100; // C
      4'b0110: return 4'b0100; // 4
      4'b0111: return 4'b0011; // 3
      4'b1000: return 4'b0001; // 1
      4'b1001: return 4'b0000; // 0
      4'b1010: return 4'b1011; // B
      4'b1011: return 4'b1001; // 9
      4'b1100: return 4'b1111; // F
      4'b1101: return 4'b1101; // D
      4'b1110: return 4'b0111; // 7
      4'b1111: return 4'b1110; // E
    endcase
  endfunction

  function logic [3:0] inv_sbox4(input logic [3:0] y);
    for (int i = 0; i < 16; i++)
      if (sbox4(i[3:0]) == y)
        return i[3:0];
    return 4'bxxxx;
  endfunction

  function logic [15:0] apply_sbox(input logic [15:0] w);
    logic [15:0] o;
    for (int i = 0; i < 4; i++)
      o[i*4 +: 4] = sbox4(w[i*4 +: 4]);
    return o;
  endfunction

  function logic [15:0] apply_inv_sbox(input logic [15:0] w);
    logic [15:0] o;
    for (int i = 0; i < 4; i++)
      o[i*4 +: 4] = inv_sbox4(w[i*4 +: 4]);
    return o;
  endfunction

  //-------------------------------------------------------------------------------
  // P-box (2-bit left rotate) and its inverse
  //-------------------------------------------------------------------------------
  function logic [15:0] pbox(input logic [15:0] w);
    return { w[13:0], w[15:14] };
  endfunction

  function logic [15:0] inv_pbox(input logic [15:0] w);
    return { w[1:0],  w[15:2]  };
  endfunction

  
  always_ff @(posedge clk or negedge reset) begin
    if (!reset) begin
      data_out <= 16'h0000;
      vaild    <= 2'b00;
    end else begin
      if (opcode == 2'b01) begin
        // Encryption path
        logic [15:0] t0, t1, t2, t3, t4;
        t0 = data_in ^ K0;           
        t1 = apply_sbox(t0);         
        t2 = pbox(t1);               
        t3 = (t2 ^ K1);              
        t4 = apply_sbox(t3);         
        t0 = pbox(t4);               
        t1 = (t0 ^ K2);              
        t2 = apply_sbox(t1);          
        data_out <= t2 ^ K3;         
        vaild    <= 2'b01;

      end else if (opcode == 2'b10) begin
        // Decryption path
        logic [15:0] u0, u1, u2, u3, u4, u5, u6, u7;
        u0 = data_in ^ K3;           
        u1 = apply_inv_sbox(u0);     
        u2 = u1 ^ K2;                
        u3 = inv_pbox(u2);           
        u4 = apply_inv_sbox(u3);     
        u5 = u4 ^ K1;               
        u6 = inv_pbox(u5);         
        u7 = apply_inv_sbox(u6);     
        data_out <= u7 ^ K0;         
        vaild    <= 2'b10;

      end else begin
        vaild    <= 2'b00;
      end
    end
  end

endmodule


