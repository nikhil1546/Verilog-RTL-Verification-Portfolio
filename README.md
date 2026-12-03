# Verilog RTL Design & Verification Portfolio

A collection of parameterized, synthesizable digital hardware modules designed in **Verilog HDL** and verified using **self-checking testbenches** and waveform analysis.

---

## Project 1: Parameterized Synchronous FIFO Buffer
* **Files:** `01_Synchronous_FIFO/sync_fifo.v` | `01_Synchronous_FIFO/tb_sync_fifo.v`
* **Simulator:** Icarus Verilog 12.0 / EPWave (EDA Playground)

### Key Features
* **Configurable Architecture:** Parameterized `DATA_WIDTH` (8-bit) and `DEPTH` (8/16-entry) using `$clog2` address width calculation.
* **Status & Protection Logic:** Generates `full` and `empty` flags and prevents memory corruption during overflow (write-when-full) and underflow (read-when-empty) conditions.

### Verification Results
* Verified reset behavior, full-capacity burst writes (`0xA0`–`0xA7`), overflow rejection (`0xFF`), and full drain reads using an automated reference queue with **0 errors**.

*(Paste your FIFO waveform screenshot right on this line using Ctrl + V)*

---

## Project 2: UART (Universal Asynchronous Receiver-Transmitter) Protocol Controller
* **Files:** `02_UART_Controller/uart_tx_rx.v` | `02_UART_Controller/tb_uart.v`
* **Simulator:** Icarus Verilog 12.0 / EPWave (EDA Playground)

### Key Features
* **8-N-1 Serial Framing:** Separate FSM-controlled Transmitter (`IDLE`, `START`, `DATA`, `STOP`) and Receiver modules supporting 1 start bit, 8 data bits (LSB-first), and 1 stop bit.
* **Mid-Bit Sampling Architecture:** Samples incoming serial data at the center of each bit period (`CLKS_PER_BIT / 2`) to eliminate clock-drift errors.

### Verification Results
* Verified full-duplex loopback transmission across multiple byte patterns (`0x55`, `0xA3`, `0xF0`) using an automated self-checking testbench with **0 errors**.

<img width="1323" height="318" alt="uart_waveform" src="https://github.com/user-attachments/assets/de777fcd-9a00-47d9-8848-58e05e3e0a54" />
