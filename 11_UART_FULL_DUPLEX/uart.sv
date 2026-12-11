/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : uart.sv
 * Description    : Full-Duplex UART Controller integrating TX and RX.
 *
 * Author         : Syed Zakria Ibrahim
 * Designation    : Software Engineer
 * Specialization : Embedded Systems & Digital Design
 * Email          : zakria.ibrahim.official@gmail.com
 *
 * Version        : 1.0
 * Date           : 2026-12-10
 *
 * Language       : SystemVerilog
 * Simulator      : Verilator
 * Waveform Tool  : GTKWave
 * ============================================================================
 */

module uart #(
    parameter int unsigned CLKS_PER_BIT = 10417
)(
    input  logic       clk,
    input  logic       reset_n,

    // UART Transmitter Interface
    input  logic       tx_start,
    input  logic [7:0] tx_data,
    output logic       tx,
    output logic       tx_busy,
    output logic       tx_done,

    // UART Receiver Interface
    input  logic       rx,
    output logic [7:0] rx_data,
    output logic       rx_valid,
    output logic       rx_busy,
    output logic       rx_framing_error
);

    // UART Transmitter
    uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) uart_tx_inst (.clk(clk), .reset_n(reset_n), .tx_start(tx_start), .tx_data(tx_data), .tx(tx), .busy(tx_busy), .done(tx_done));

    // UART Receiver
    uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) uart_rx_inst (.clk(clk), .reset_n(reset_n), .rx(rx), .data_out(rx_data), .data_valid(rx_valid), .busy(rx_busy), .framing_error(rx_framing_error));

endmodule
