
/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : uart_rx_tb.sv
 * Description    : Testbench for UART Receiver.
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

module uart_rx_tb;

    localparam int unsigned CLKS_PER_BIT = 10417;

    logic clk;
    logic reset_n;
    logic rx;

    logic [7:0] data_out;
    logic data_valid;
    logic busy;
    logic framing_error;

    uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) dut (.clk(clk), .reset_n(reset_n), .rx(rx), .data_out(data_out), .data_valid(data_valid), .busy(busy), .framing_error(framing_error));

    // 100 MHz clock generation
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // UART transmission task
    task automatic send_and_check(input logic [7:0] test_data);

        // Start bit
        @(negedge clk);
        rx = 1'b0;
        repeat (CLKS_PER_BIT) @(negedge clk);

        // Eight data bits, LSB first
        for (int i = 0; i < 8; i++) begin
            rx = test_data[i];
            repeat (CLKS_PER_BIT) @(negedge clk);
        end

        // Stop bit
        rx = 1'b1;

        // Wait for receiver to complete
        wait (data_valid || framing_error);

        if (framing_error !== 1'b0) begin
            $fatal(1, "FAIL: Framing error detected.");
        end

        if (data_valid !== 1'b1) begin
            $fatal(1, "FAIL: data_valid was not asserted.");
        end

        if (data_out !== test_data) begin
            $fatal(1, "FAIL: Expected 0x%02X, received 0x%02X.", test_data, data_out);
        end

        if (busy !== 1'b0) begin
            $fatal(1, "FAIL: busy did not deassert after reception.");
        end

        $display("Received: 0x%02X | PASS", data_out);
        $display("data_valid: %0b | busy: %0b | framing_error: %0b", data_valid, busy, framing_error);

        // Complete the stop-bit interval before next transmission
        repeat (CLKS_PER_BIT / 2) @(negedge clk);

    endtask

    initial begin

        reset_n = 1'b0;
        rx      = 1'b1;

        $dumpfile("uart_rx_tb.vcd");
        $dumpvars(0, uart_rx_tb);

        $display("\n========================================");
        $display("          UART RX TESTBENCH");
        $display("========================================");

        // Apply reset
        repeat (5) @(posedge clk);
        @(negedge clk);
        reset_n = 1'b1;

        // Test first byte
        $display("\nTest 1: Transmitting 0xA5");
        send_and_check(8'hA5);

        // Test second byte
        $display("\nTest 2: Transmitting 0x3C");
        send_and_check(8'h3C);

        $display("----------------------------------------");
        $display("UART RX TEST PASSED");
        $display("========================================\n");

        #20;
        $finish;

    end

endmodule
