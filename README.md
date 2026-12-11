# UART (Transmitter + Receiver) in Verilog on Spartan-7

A complete UART designed in Verilog, implemented in Vivado and tested on an AMD/Xilinx Spartan-7 FPGA.

**Demo video:** [Watch here](https://youtu.be/oL47y3Aj3RU)

## What I built

- **UART transmitter** (`uart_tx.v`): converts an 8-bit byte into a serial frame
- **UART receiver** (`uart_rx.v`): converts the serial frame back into an 8-bit byte and flags framing errors
- **Top module** (`uart_top.v`): connects the transmitter's `tx` to the receiver's `rx` for a loopback test
- **Constraints file** (`.xdc`): maps the design's ports to the board's switches, buttons, LEDs and clock
- **Hardware test:** programmed the FPGA and verified it works on the board

## Specifications

| Parameter    | Value                                         |
|--------------|-----------------------------------------------|
| Baud rate    | 9600                                          |
| Frame format | 1 start bit, 8 data bits (LSB first), 1 stop bit, no parity |
| System clock | 100 MHz (10417 clock cycles per bit)          |
| Reset        | Synchronous, active high                      |

## How the hardware test works

TX and RX are connected inside the FPGA (internal loopback):

```
switches data[7:0] --> uart_tx --> tx --> uart_rx --> data_out[7:0] --> LEDs
send input --------------^                  error --> LED
```

1. Set a byte on the switches.
2. Assert `send`.
3. The transmitter serializes the byte (start bit, 8 data bits, stop bit).
4. The receiver samples the line, rebuilds the byte, and checks the stop bit.
5. The same byte appears on the LEDs, and the `error` LED stays off.

This confirms that the baud timing, bit order, and frame handling of both modules work together on real hardware.

## Transmitter (`uart_tx.v`)

- 4-state FSM: `IDLE`, `START`, `DATA`, `STOP`
- Baud tick generator (counts 10417 clocks per bit)
- 3-bit counter to select which data bit is on the line
- Input byte is latched when `send` is accepted, so changing `data` mid-frame does not affect the output
- `busy` output is high while a frame is being sent
- Supports back-to-back bytes: if `send` is high during `STOP`, the next frame starts immediately

| Port    | Dir    | Width | Description                    |
|---------|--------|-------|--------------------------------|
| `clk`   | input  | 1     | System clock                   |
| `reset` | input  | 1     | Synchronous reset, active high |
| `data`  | input  | 8     | Byte to transmit               |
| `send`  | input  | 1     | Start transmission             |
| `tx`    | output | 1     | Serial output                  |
| `busy`  | output | 1     | High while transmitting        |

## Receiver (`uart_rx.v`)

- 2-flip-flop synchronizer on the `rx` input, since the incoming line is asynchronous to the system clock (prevents metastability)
- 4-state FSM: `IDLE`, `START`, `DATA`, `STOP`
- Detects the falling edge of the start bit, waits half a bit period, and re-checks that the line is still low (rejects glitches)
- Samples each data bit at the center of the bit period
- Checks the stop bit and sets `error` on a framing error (stop bit not high)

| Port    | Dir    | Width | Description                    |
|---------|--------|-------|--------------------------------|
| `clk`   | input  | 1     | System clock                   |
| `reset` | input  | 1     | Synchronous reset, active high |
| `rx`    | input  | 1     | Serial input                   |
| `data`  | output | 8     | Received byte                  |
| `error` | output | 1     | Framing error flag             |

## Top module (`uart_top.v`)

Instantiates `uart_tx` and `uart_rx` and connects `tx` directly to `rx`. Its ports (`clk`, `reset`, `send`, `data`, `data_out`, `error`) are the ones mapped to board pins in the constraints file.

## Repository files

```
.
├── src/
│   ├── uart_tx.v      transmitter
│   ├── uart_rx.v      receiver
│   └── uart_top.v     loopback top module
├── constraints/
│   └── CONSTRAINTS_FILE_NAME.xdc    pin mapping for the board
└── README.md
```

## How to run

1. Create a Vivado project for your Spartan-7 part.
2. Add `uart_tx.v`, `uart_rx.v`, and `uart_top.v` as design sources, with `uart_top` as the top module.
3. Add the `.xdc` file as a constraints source (edit the pins if your board is different).
4. Run synthesis, implementation, and generate the bitstream.
5. Program the FPGA, set a byte on the switches, and assert `send`. The byte appears on the LEDs.

## Hardware used

- FPGA: AMD/Xilinx Spartan-7
- Board: XC7S50-CSG324A
- Tool: Vivado 



## Author

Chetan, B.Tech Electrical Engineering (IC Design), IIT Hyderabad
