/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : spi_rx_tb.sv
 * Description    : Testbench for SPI Master Receiver.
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

module spi_rx_tb;

    localparam int unsigned CLKS_PER_HALF_PERIOD = 2;

    logic clk;
    logic reset_n;

    logic rx_start;
    logic miso;

    logic sclk;
    logic cs_n;

    logic [7:0] data_out;
    logic data_valid;
    logic busy;

    spi_rx #(.CLKS_PER_HALF_PERIOD(CLKS_PER_HALF_PERIOD), .CPOL(1'b0), .CPHA(1'b0)) dut (.clk(clk), .reset_n(reset_n), .rx_start(rx_start), .miso(miso), .sclk(sclk), .cs_n(cs_n), .data_out(data_out), .data_valid(data_valid), .busy(busy));

    // 100 MHz system clock
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // SPI slave simulation task
    task automatic send_and_check(input logic [7:0] test_data);

        @(negedge clk);
        miso = test_data[7];
        rx_start = 1'b1;

        @(negedge clk);
        rx_start = 1'b0;

        if (busy !== 1'b1) begin
            $fatal(1, "FAIL: busy did not assert.");
        end

        if (cs_n !== 1'b0) begin
            $fatal(1, "FAIL: Chip select did not assert.");
        end

        $display("\nExpected Data: 0x%02X", test_data);
        $display("----------------------------------------");

        // Drive remaining bits on falling SCLK edges
        for (int i = 6; i >= 0; i--) begin
            @(negedge sclk);
            miso = test_data[i];
        end

        // Wait for reception completion
        wait (data_valid === 1'b1);

        if (data_out !== test_data) begin
            $fatal(1, "FAIL: Expected 0x%02X, received 0x%02X.", test_data, data_out);
        end

        if (busy !== 1'b0) begin
            $fatal(1, "FAIL: busy did not deassert.");
        end

        if (cs_n !== 1'b1) begin
            $fatal(1, "FAIL: Chip select did not deassert.");
        end

        $display("Received Data: 0x%02X | PASS", data_out);
        $display("data_valid   : %0b | PASS", data_valid);
        $display("busy         : %0b | PASS", busy);
        $display("cs_n         : %0b | PASS", cs_n);
        $display("----------------------------------------");

        @(negedge clk);

    endtask

    initial begin

        reset_n = 1'b0;
        rx_start = 1'b0;
        miso = 1'b0;

        $dumpfile("spi_rx_tb.vcd");
        $dumpvars(0, spi_rx_tb);

        $display("\n========================================");
        $display("          SPI RX TESTBENCH");
        $display("========================================");
        $display("SPI Mode       : 0");
        $display("Data Width     : 8 bits");
        $display("Bit Order      : MSB First");
        $display("System Clock   : 100 MHz");
        $display("SPI Clock      : 25 MHz");

        // Apply reset
        repeat (5) @(posedge clk);
        @(negedge clk);
        reset_n = 1'b1;

        // Test first byte
        $display("\nTest 1: Receiving 0xA5");
        send_and_check(8'hA5);

        // Test second byte
        $display("\nTest 2: Receiving 0x3C");
        send_and_check(8'h3C);

        $display("\n========================================");
        $display("       SPI RX TEST PASSED");
        $display("========================================\n");

        #20;
        $finish;

    end

endmodule
