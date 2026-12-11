
/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : uart_tx_tb.sv
 * Description    : Testbench for UART Transmitter.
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

module uart_tx_tb;

    localparam int unsigned CLKS_PER_BIT = 10417;

    logic clk;
    logic reset_n = 1'b0;

    logic tx_start = 1'b0;
    logic [7:0] tx_data = 8'h00;

    logic tx;
    logic busy;
    logic done;

    uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) dut (.clk(clk), .reset_n(reset_n), .tx_start(tx_start), .tx_data(tx_data), .tx(tx), .busy(busy), .done(done));

    // 100 MHz clock generation
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin

        $dumpfile("uart_tx_tb.vcd");
        $dumpvars(0, uart_tx_tb);

        $display("\n========================================");
        $display("          UART TX TESTBENCH");
        $display("========================================");

        // Apply reset
        repeat (5) @(posedge clk);
        @(negedge clk);
        reset_n = 1'b1;

        // Prepare transmission data
        tx_data = 8'hA5;

        // Start transmission
        @(negedge clk);
        tx_start = 1'b1;

        @(negedge clk);
        tx_start = 1'b0;

        // Check busy signal
        if (busy !== 1'b1) begin
            $fatal(1, "FAIL: busy did not assert after transmission started.");
        end

        $display("\nTransmitting Data: 0x%02X", tx_data);
        $display("----------------------------------------");

        // Check start bit
        repeat (CLKS_PER_BIT / 2) @(posedge clk);

        if (tx !== 1'b0) begin
            $fatal(1, "FAIL: Start bit is incorrect.");
        end

        $display("Start Bit : %0b | PASS", tx);

        // Check eight data bits
        for (int i = 0; i < 8; i++) begin

            repeat (CLKS_PER_BIT) @(posedge clk);

            if (tx !== tx_data[i]) begin
                $fatal(1, "FAIL: Data bit %0d incorrect. Expected %0b, got %0b.", i, tx_data[i], tx);
            end

            $display("Data Bit %0d : %0b | PASS", i, tx);

        end

        // Check stop bit
        repeat (CLKS_PER_BIT) @(posedge clk);

        if (tx !== 1'b1) begin
            $fatal(1, "FAIL: Stop bit is incorrect.");
        end

        $display("Stop Bit  : %0b | PASS", tx);

        // Wait for transmission completion
        wait (done === 1'b1);

        if (busy !== 1'b0) begin
            $fatal(1, "FAIL: busy did not deassert after transmission.");
        end

        $display("busy      : %0b | PASS", busy);
        $display("done      : %0b | PASS", done);

        $display("----------------------------------------");
        $display("UART TX TEST PASSED");
        $display("========================================\n");

        #20;
        $finish;

    end

endmodule
