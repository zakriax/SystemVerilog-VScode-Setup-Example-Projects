/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : uart_tb.sv
 * Description    : Full-Duplex UART Loopback Testbench.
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

module uart_tb;

    localparam int unsigned CLKS_PER_BIT = 10417;

    logic clk;
    logic reset_n;

    // Transmitter signals
    logic tx_start;
    logic [7:0] tx_data;
    logic tx;
    logic tx_busy;
    logic tx_done;

    // Receiver signals
    logic [7:0] rx_data;
    logic rx_valid;
    logic rx_busy;
    logic rx_framing_error;

    // Loopback connection
    uart #(.CLKS_PER_BIT(CLKS_PER_BIT)) dut (.clk(clk), .reset_n(reset_n), .tx_start(tx_start), .tx_data(tx_data), .tx(tx), .tx_busy(tx_busy), .tx_done(tx_done), .rx(tx), .rx_data(rx_data), .rx_valid(rx_valid), .rx_busy(rx_busy), .rx_framing_error(rx_framing_error));

    // 100 MHz system clock
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // UART loopback test task
    task automatic send_and_check(input logic [7:0] test_data);

        // Prepare transmission
        @(negedge clk);
        tx_data = test_data;
        tx_start = 1'b1;

        @(negedge clk);
        tx_start = 1'b0;

        // Check transmitter status
        if (tx_busy !== 1'b1) begin
            $fatal(1, "FAIL: TX busy did not assert.");
        end

        $display("\nTransmitting: 0x%02X", test_data);

        // Wait for receiver to finish
        wait (rx_valid === 1'b1);

        // Wait for transmission completion
        @(posedge tx_done);

        // Verify received data
        if (rx_data !== test_data) begin
            $fatal(1, "FAIL: Expected 0x%02X, received 0x%02X.", test_data, rx_data);
        end

        if (rx_framing_error !== 1'b0) begin
            $fatal(1, "FAIL: UART framing error detected.");
        end

        if (tx_busy !== 1'b0) begin
            $fatal(1, "FAIL: TX busy did not deassert.");
        end

        if (rx_busy !== 1'b0) begin
            $fatal(1, "FAIL: RX busy did not deassert.");
        end

        $display("Received      : 0x%02X | PASS", rx_data);
        $display("TX Done       : %0b | PASS", tx_done);
        $display("RX Valid      : %0b | PASS", rx_valid);
        $display("TX Busy       : %0b | PASS", tx_busy);
        $display("RX Busy       : %0b | PASS", rx_busy);
        $display("Framing Error : %0b | PASS", rx_framing_error);
        $display("----------------------------------------");

        @(negedge clk);

    endtask

    initial begin

        reset_n = 1'b0;
        tx_start = 1'b0;
        tx_data = 8'h00;

        $dumpfile("uart_tb.vcd");
        $dumpvars(0, uart_tb);

        $display("\n========================================");
        $display("       FULL-DUPLEX UART TESTBENCH");
        $display("========================================");
        $display("System Clock : 100 MHz");
        $display("Baud Rate    : 9600");
        $display("Data Bits    : 8");
        $display("Parity       : None");
        $display("Stop Bits    : 1");
        $display("Mode         : Full Duplex");
        $display("Test         : TX-to-RX Loopback");

        // Apply reset
        repeat (5) @(posedge clk);
        @(negedge clk);
        reset_n = 1'b1;

        // Test first byte
        send_and_check(8'hA5);

        // Test second byte
        send_and_check(8'h3C);

        // Test third byte
        send_and_check(8'h96);

        $display("\n========================================");
        $display("     FULL-DUPLEX UART TEST PASSED");
        $display("========================================\n");

        #20;
        $finish;

    end

    // Temporary TX completion monitor
    always @(posedge clk) begin
        if (tx_done) begin
            $display("[%0t ns] TX DONE PULSE DETECTED", $time);
        end
    end

endmodule
