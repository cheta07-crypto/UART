# UART Transmitter in Verilog

A UART transmitter (TX) written in Verilog for an AMD/Xilinx Spartan-7 FPGA, developed in Vivado. This is a work in progress, and I'm improving it step by step (see the roadmap below).

## Current status

- [x] Basic FSM-based transmitter (1 start bit, 8 data bits LSB first, 1 stop bit)
- [x] Testbench with waveform verification in Vivado
- [ ] Baud rate generator
- [ ] Data capture register and `busy` output
- [ ] Registered `tx` output (glitch-free)
- [ ] Simplified FSM (IDLE / START / DATA / STOP with bit counter)
- [ ] Self-checking testbench
- [ ] Run on Spartan-7 board and view output on a PC serial terminal

## Frame format

```
Idle (1) | Start (0) | D0 | D1 | D2 | D3 | D4 | D5 | D6 | D7 | Stop (1) | Idle (1)
```

- 1 start bit (line pulled low)
- 8 data bits, LSB first
- 1 stop bit (line high)
- No parity

## Interface

| Port    | Direction | Width | Description                          |
|---------|-----------|-------|--------------------------------------|
| `clk`   | input     | 1     | System clock                         |
| `reset` | input     | 1     | Synchronous reset, active high       |
| `data`  | input     | 8     | Byte to transmit                     |
| `start` | input     | 1     | Begin transmission when in IDLE      |
| `tx`    | output    | 1     | Serial output line                   |

## Design overview

The transmitter is a Moore-style FSM with 11 states: `IDLE`, `star` (start bit), `s0` to `s7` (one per data bit), and `stop`.

- In `IDLE`, the FSM waits for `start`.
- In `star`, `tx` is driven low.
- In `s0` to `s7`, `tx` is driven with `data[0]` to `data[7]`.
- In `stop`, `tx` is driven high, then the FSM returns to `IDLE` (or goes straight to `star` if `start` is still asserted).

In this first version each state lasts one clock cycle. A baud rate generator will be added so each bit lasts `CLK_FREQ / BAUD_RATE` clock cycles.

## Simulation (Vivado)

The testbench (`tb/uart_tx_tb.v`) sends the byte `0xCC` (`8'b11001100`).

Expected `tx` sequence after `start` is asserted:

```
0 (start) | 0 0 1 1 0 0 1 1 (data, LSB first) | 1 (stop)
```

![Waveform](docs.png)

### How to run

1. Create a new Vivado project targeting your Spartan-7 part.
2. Add `src/uart_tx.v` as a design source.
3. Add `tb/uart_tx_tb.v` as a simulation source.
4. Run Simulation > Run Behavioral Simulation.

## Repository structure

```
.
├── src/
│   └── uart_tx.v
├── tb/
│   └── uart_tx_tb.v
├── docs/
│   └── waveform.png
└── README.md
```

## Known limitations (to be fixed)

- No baud rate divider, so `tx` changes every clock cycle.
- `data` is not latched, so changing it mid-frame changes the output.
- No `busy` flag for the sender.
- `tx` is combinational and may glitch. It should be driven from a flip-flop.
- `case` statement has no `default` and `next_state` has no default assignment, which risks inferred latches.

## Roadmap

1. Add a baud tick generator (parameterized `CLK_FREQ` and `BAUD`)
2. Latch input data on `start`, add `busy`, register `tx`
3. Collapse to a 4-state FSM with a 3-bit bit counter
4. Write a self-checking testbench
5. Add the pin constraints (`.xdc`) and run on the Spartan-7 board
6. Verify output on a PC using a serial terminal (PuTTY / Tera Term)
7. Optional: parity bit and configurable stop bits

## Target hardware

- FPGA: AMD/Xilinx Spartan-7
- Board: _add your board name here_
- System clock: _add clock frequency here_
- Tool: Vivado _(add version)_

## Author

Chetan, B.Tech Electrical Engineering (IC Design), IIT Hyderabad
