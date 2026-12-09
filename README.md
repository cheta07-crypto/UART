# UART in Verilog

UART implementation in Verilog for an AMD/Xilinx Spartan-7 FPGA, developed in Vivado.

## Status

- [x] Transmitter (TX) - done
- [ ] Receiver (RX) - next

## What the transmitter does

- Sends one byte at a time over a single serial line (`tx`)
- Frame format: 1 start bit, 8 data bits (LSB first), 1 stop bit, no parity
- Runs at 9600 baud using a baud tick generator (assumes a 100 MHz clock)
- Uses a 4-state FSM: `IDLE`, `START`, `DATA`, `STOP`
- Latches the input byte when `send` is asserted, so changing `data` mid-frame does not affect the output
- Provides a `busy` output that stays high while a frame is being sent
- Supports back-to-back bytes: if `send` is high during `STOP`, the next frame starts immediately

## Ports

| Port    | Direction | Width | Description                      |
|---------|-----------|-------|----------------------------------|
| `clk`   | input     | 1     | System clock                     |
| `reset` | input     | 1     | Synchronous reset, active high   |
| `data`  | input     | 8     | Byte to transmit                 |
| `send`  | input     | 1     | Start transmission               |
| `tx`    | output    | 1     | Serial output                    |
| `busy`  | output    | 1     | High while transmitting          |

## Files

- `src/uart_tx.v` - transmitter

## Author

Chetan, B.Tech Electrical Engineering (IC Design), IIT Hyderabad
