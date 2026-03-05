// 4-bit substitution box
function automatic logic [3:0] sbox(input logic [3:0] nibble);
  case (nibble)
    4'h0: return 4'hA;  
    4'h1: return 4'h5;  
    4'h2: return 4'h8;
    4'h3: return 4'h2;
    4'h4: return 4'h6;
    4'h5: return 4'hC;
    4'h6: return 4'h4;
    4'h7: return 4'h3;
    4'h8: return 4'h1;
    4'h9: return 4'h0;  
    4'hA: return 4'hB;
    4'hB: return 4'h9;
    4'hC: return 4'hF;
    4'hD: return 4'hD;
    4'hE: return 4'h7;
    4'hF: return 4'hE;
    default: return 4'h0;  // safety default
  endcase
endfunction

// Inverse S-box: find input that maps to given output
function automatic logic [3:0] inv_sbox(input logic [3:0] nibble);
  for (int i = 0; i < 16; i++) 
    if (sbox(i) == nibble) 
      return i;           // return the matching index
  return 4'hx;            // invalid case
endfunction

// Apply S-box to each 4-bit chunk of a 16-bit word
function automatic logic [15:0] apply_sbox(input logic [15:0] w);
  logic [15:0] o;
  for (int i = 0; i < 4; i++) 
    o[i*4 +: 4] = sbox(w[i*4 +: 4]);  // process nibble-by-nibble
  return o;
endfunction

// Apply inverse S-box to each nibble
function automatic logic [15:0] apply_inv_sbox(input logic [15:0] w);
  logic [15:0] o;
  for (int i = 0; i < 4; i++) 
    o[i*4 +: 4] = inv_sbox(w[i*4 +: 4]);
  return o;
endfunction

// P-box: 2-bit left rotate to permute bits
function automatic logic [15:0] pbox(input logic [15:0] w);
  return { w[13:0], w[15:14] };  // wrap top bits around
endfunction

// Inverse P-box: 2-bit right rotate
function automatic logic [15:0] inv_pbox(input logic [15:0] w);
  return { w[1:0], w[15:2] };   // wrap bottom bits around
endfunction

// Extract 16-bit round key from 32-bit key depending on round index
function automatic logic [15:0] key_extract(input logic [31:0] key, int idx);
  case (idx)
    0: return { key[7:0],  key[23:16] }; 
    1: return key[15:0];                  
    2: return { key[7:0],  key[31:24] };  
    3: return { key[15:8], key[31:24] };  
    default: return 16'h0;                
  endcase
endfunction

// Reference encryption implementation matching DUT’s SPN rounds
function automatic logic [15:0] encrypt_ref(
  input logic [15:0] pt,
  input logic [31:0] key
);
  logic [15:0] t0, t1, t2;
  t0 = pt ^ key_extract(key, 0);   // add round key 0
  t1 = apply_sbox(t0);             // S-box layer
  t2 = pbox(t1) ^ key_extract(key, 1);  // P-box + key 1
  t1 = apply_sbox(t2);             // S-box
  t0 = pbox(t1) ^ key_extract(key, 2);  // P-box + key 2
  t1 = apply_sbox(t0);             // S-box
  return t1 ^ key_extract(key, 3); // final key mix
endfunction

// Reference decryption (inverse of encryption)
function automatic logic [15:0] decrypt_ref(
  input logic [15:0] ct,
  input logic [31:0] key
);
  logic [15:0] u0, u1, u2, u3, u4, u5, u6, u7;
  u0 = ct ^ key_extract(key, 3);      // remove final key
  u1 = apply_inv_sbox(u0);            // inverse S-box
  u2 = u1 ^ key_extract(key, 2);      // remove key 2
  u3 = inv_pbox(u2);                  // inverse P-box
  u4 = apply_inv_sbox(u3);            // inverse S-box
  u5 = u4 ^ key_extract(key, 1);      // remove key 1
  u6 = inv_pbox(u5);                  // inverse P-box
  u7 = apply_inv_sbox(u6);            // inverse S-box
  return u7 ^ key_extract(key, 0);    // final remove key 0
endfunction
