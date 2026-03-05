# 🔐 SPN-CU Verification — UVM-Based Chip Design Verification

> **ENCS5337 — Chip Design Verification | Birzeit University, Spring 2024-2025**

A complete **Universal Verification Methodology (UVM)** testbench for verifying a SystemVerilog implementation of a cryptographic **Substitution-Permutation Network Control Unit (SPN-CU)**.

---

## 👥 Team

| Name | Student ID |
|------|------------|
| Asma'a Shejaeya | 1210084 |
| Lana Batnij | 1200308 |
| Doaa Hatu | 1211088 |

**Instructor:** Dr. Ayman Hurob

---

## 📖 Overview

The **SPN-CU** is a lightweight cryptographic module that implements a Substitution-Permutation Network cipher. It supports both **encryption** and **decryption** through iterative S-box substitution, P-box permutation, and round-key mixing operations over **3 encryption rounds**.

This repository contains the full UVM verification environment built to validate the functional correctness and edge-case robustness of the SPN-CU design.

---

## 🧩 DUT — Design Under Test

### Block Diagram

```
        ┌──────────────────────────────────────┐
clk ───►│                                      ├───► data_out [15:0]
rst_n ──►│     Cryptographic SPN               │
opcode ──►│     Encryption / Decryption Unit    ├───► valid [1:0]
data_in ─►│                                      │
key ─────►│                                      │
        └──────────────────────────────────────┘
```

### Port Description

| Port | Width | Direction | Description |
|------|-------|-----------|-------------|
| `clk` | 1-bit | Input | Clock signal |
| `rst_n` | 1-bit | Input | Active-low reset |
| `opcode` | 2-bit | Input | `00`: NOP, `01`: Encrypt, `10`: Decrypt |
| `data_in` | 16-bit | Input | Plaintext or ciphertext input |
| `key` | 32-bit | Input | Secret encryption key |
| `data_out` | 16-bit | Output | Ciphertext or plaintext output |
| `valid` | 2-bit | Output | `00`: IDLE, `01`: Encrypt done, `10`: Decrypt done |

### Key Functionalities

- **Reset behavior** — clears internal state, prepares for new operation
- **Key scheduling** — derives round keys K0–K3 from the 32-bit secret key
- **Encryption** — 3 rounds of S-box substitution → P-box permutation → XOR with round key
- **Decryption** — inverse operations in reverse order (inv S-box, inv P-box)
- **Invalid opcode handling** — opcode `11` results in zero output and zero valid

---

## 🏗️ Verification Environment

The testbench follows the standard **UVM layered architecture**:

```
┌─────────────────────────────────────────┐
│                  TEST                   │
│  ┌──────────────────────────────────┐   │
│  │           ENVIRONMENT            │   │
│  │  ┌───────────────┐  ┌─────────┐  │   │
│  │  │     AGENT     │  │  SCORE  │  │   │
│  │  │ ┌───────────┐ │  │ BOARD   │  │   │
│  │  │ │ SEQUENCER │ │  └─────────┘  │   │
│  │  │ ├───────────┤ │               │   │
│  │  │ │  DRIVER   │ │               │   │
│  │  │ ├───────────┤ │               │   │
│  │  │ │  MONITOR  │ │               │   │
│  │  │ └───────────┘ │               │   │
│  │  └───────────────┘               │   │
│  │           INTERFACE              │   │
│  │              DUT                 │   │
│  └──────────────────────────────────┘   │
└─────────────────────────────────────────┘
```

### UVM Components

| Component | Role |
|-----------|------|
| **Sequence Item** | Defines the transaction format (`data_in`, `key`, `opcode`, `data_out`, `valid`) |
| **Sequence** | Generates directed and constrained-random stimulus |
| **Sequencer** | Arbitrates transactions between sequence and driver |
| **Driver** | Drives pin-level signals through the virtual interface |
| **Monitor** | Observes DUT I/O and forwards transactions to the scoreboard |
| **Scoreboard** | Compares DUT output against golden reference model |
| **Agent** | Bundles driver, sequencer, and monitor into one reusable component |
| **Environment** | Instantiates agent and scoreboard; wires analysis ports |
| **Test** | Top-level class; launches all sequences, prints topology |

---

## ✅ Verification Plan

### Methodology

- **Directed Testing** — hand-crafted golden vectors for known plaintext/key/ciphertext triples; exercises every opcode and round boundary
- **Constrained-Random Testing** — broad coverage over key/plaintext combinations using `rand` fields with constraints
- **Scoreboarding** — automatic comparison of DUT outputs against a software golden reference model

### Test Sequences

| # | Test Sequence | Description |
|---|---------------|-------------|
| 1 | `basic_enc_seq` | Encrypt known plaintext with known key, check ciphertext |
| 2 | `basic_dec_seq` | Decrypt known ciphertext with known key, validate plaintext |
| 3 | `noop_seq` | Verify opcode `00` produces no output |
| 4 | `enc_seq` | Randomized encryption tests |
| 5 | `dec_seq` | Randomized decryption tests |
| 6 | `invalid_seq` | Opcode `11` → expect `data_out = 0`, `valid = 0` |
| 7 | `golden_seq` | Sweep of golden reference comparisons |
| 8 | `corner_seq` | All corner-case scenarios (see below) |

### Corner Cases

| Scenario | `data_in` | `secret_key` | Purpose |
|----------|-----------|--------------|---------|
| All-zero inputs | `0x0000` | `0x00000000` | Checks no signal transitions |
| All-one inputs | `0xFFFF` | `0xFFFFFFFF` | Validates maximal binary values |
| Alternating bits | `0xAAAA` / `0x5555` | `0xAAAAAAAA` / `0x55555555` | Detects bit-masking/shifting errors |
| Single-bit set | `0x0001` | `0x00000001` | Tests S-box/P-box diffusion |
| Single-bit reset | `0xFFFE` | — | Reveals near-complete signal sensitivity |
| Repeated key, varied data | fixed key | varied | Tracks output sensitivity to input changes |
| Varied key, fixed data | fixed data | varied | Verifies key scheduling logic |
| Reset mid-operation | — | — | Verifies pipeline/FSM reset behavior |
| Invalid opcode | `opcode = 2'b11` | — | Checks graceful handling of undefined ops |

### Named Test Cases

| Test Name | Description |
|-----------|-------------|
| `ENC_basic` | Encrypt known plaintext, check against expected ciphertext |
| `DEC_basic` | Decrypt known ciphertext, validate original plaintext |
| `Reset_during_op` | Assert `rst_n = 0` mid-encryption |
| `Randomized_inputs` | Random key + data combinations |
| `Valid_signal_check` | Confirm `valid` flag asserts correctly after operation |
| `Noop_behavior` | Confirm opcode `00` results in no output |

---

## 📊 Results

All test sequences passed with **zero mismatches** between DUT outputs and the golden reference model.

- ✅ Functional correctness verified across all opcodes and round boundaries
- ✅ Corner cases handled correctly
- ✅ Reset behavior validated mid-operation
- ✅ Invalid opcode `11` correctly produces zero output
- ✅ UVM topology successfully built and printed during simulation

---

## 🗂️ Repository Structure

```
spn-cu-verification/
├── rtl/
│   └── spn_cu.sv          # DUT — SPN-CU design
├── tb/
│   ├── spn_if.sv          # SystemVerilog Interface
│   ├── spn_txn.sv         # Sequence Item (transaction)
│   ├── spn_sequence.sv    # All UVM sequences
│   ├── spn_sequencer.sv   # Sequencer
│   ├── spn_driver.sv      # Driver
│   ├── spn_monitor.sv     # Monitor
│   ├── spn_scoreboard.sv  # Scoreboard + golden reference model
│   ├── spn_agent.sv       # Agent
│   ├── spn_env.sv         # Environment
│   ├── spn_test.sv        # Top-level test
│   └── tb_top.sv          # Testbench top module
├── sim/
│   └── spn_wave.vcd       # Waveform output
├── docs/
│   ├── verification_plan.pdf
│   └── project_paper.pdf
└── README.md
```

---

## 🚀 Running the Simulation

### Prerequisites

- A SystemVerilog simulator with UVM support (e.g., **Synopsys VCS**, **Cadence Xcelium**, or **Mentor QuestaSim**)
- UVM 1.2 library

### Steps

```bash
# Clone the repository
git clone https://github.com/<your-username>/spn-cu-verification.git
cd spn-cu-verification

# Compile (example with VCS)
vcs -sverilog -ntb_opts uvm-1.2 \
    rtl/spn_cu.sv \
    tb/*.sv \
    -timescale=1ns/1ps \
    -o simv

# Run simulation
./simv +UVM_TESTNAME=spn_test +UVM_VERBOSITY=UVM_MEDIUM

# View waveform
gtkwave sim/spn_wave.vcd
```

---

## 📚 References

- Birzeit University — ENCS5337 Chip Design Verification Course
- UVM 1.2 Class Reference, Accellera
- SPN cipher architecture based on Stinson's *Cryptography: Theory and Practice*

---

## 📄 License

This project is submitted as academic coursework at **Birzeit University**. All rights reserved by the authors.
