# UART in Verilog

UART implementation in Verilog for an AMD/Xilinx Spartan-7 FPGA, developed in Vivado.

## Status

- [x] Transmitter (TX)
- [x] Receiver (RX)
- [ ] Loopback test (TX to RX) and run on board

## Transmitter (`uart_tx.v`)

- Sends one byte at a time over a single serial line (`tx`)
- Frame format: 1 start bit, 8 data bits (LSB first), 1 stop bit, no parity
- 9600 baud using a baud tick generator (assumes a 100 MHz clock)
- 4-state FSM: `IDLE`, `START`, `DATA`, `STOP`
- Latches the input byte when `send` is asserted, so changing `data` mid-frame does not affect the output
- `busy` output stays high while a frame is being sent
- Supports back-to-back bytes: if `send` is high during `STOP`, the next frame starts immediately

| Port    | Direction | Width | Description                    |
|---------|-----------|-------|--------------------------------|
| `clk`   | input     | 1     | System clock                   |
| `reset` | input     | 1     | Synchronous reset, active high |
| `data`  | input     | 8     | Byte to transmit               |
| `send`  | input     | 1     | Start transmission             |
| `tx`    | output    | 1     | Serial output                  |
| `busy`  | output    | 1     | High while transmitting        |

## Receiver (`uart_rx.v`)

- Receives one byte at a time from a single serial line (`rx`)
- Same frame format and baud rate as the transmitter (9600 baud, 100 MHz clock)
- 4-state FSM: `IDLE`, `START`, `DATA`, `STOP`
- Detects the falling edge of the start bit, then waits half a bit period and checks that the line is still low (rejects glitches)
- Samples each data bit at the center of the bit period
- Checks the stop bit and sets the `error` flag on a framing error (stop bit not high)

| Port    | Direction | Width | Description                         |
|---------|-----------|-------|-------------------------------------|
| `clk`   | input     | 1     | System clock                        |
| `reset` | input     | 1     | Synchronous reset, active high      |
| `rx`    | input     | 1     | Serial input                        |
| `data`  | output    | 8     | Received byte                       |
| `error` | output    | 1     | Framing error flag                  |

## Files

- `src/uart_tx.v` - transmitter
- `src/uart_rx.v` - receiver

## Author

Chetan, B.Tech Electrical Engineering (IC Design), IIT Hyderabad
