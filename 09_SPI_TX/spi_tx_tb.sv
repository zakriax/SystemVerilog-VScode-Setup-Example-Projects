/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : spi_tx_tb.sv
 * Description    : Testbench for SPI Master Transmitter.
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

module spi_tx_tb;

    localparam int unsigned CLKS_PER_HALF_PERIOD = 2;

    logic clk;
    logic reset_n;

    logic tx_start;
    logic [7:0] tx_data;

    logic sclk;
    logic mosi;
    logic cs_n;

    logic busy;
    logic done;

    spi_tx #(.CLKS_PER_HALF_PERIOD(CLKS_PER_HALF_PERIOD), .CPOL(1'b0), .CPHA(1'b0)) dut (.clk(clk), .reset_n(reset_n), .tx_start(tx_start), .tx_data(tx_data), .sclk(sclk), .mosi(mosi), .cs_n(cs_n), .busy(busy), .done(done));

    // 100 MHz system clock
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // SPI transmission test task
    task automatic send_and_check(input logic [7:0] test_data);

        @(negedge clk);
        tx_data = test_data;
        tx_start = 1'b1;

        @(negedge clk);
        tx_start = 1'b0;

        if (busy !== 1'b1) begin
            $fatal(1, "FAIL: busy did not assert.");
        end

        if (cs_n !== 1'b0) begin
            $fatal(1, "FAIL: Chip select did not assert.");
        end

        $display("\nTransmitting: 0x%02X", test_data);
        $display("----------------------------------------");

        // Sample eight bits, MSB first
        for (int i = 7; i >= 0; i--) begin

            @(posedge sclk);
            #1;

            if (mosi !== test_data[i]) begin
                $fatal(1, "FAIL: Bit %0d incorrect. Expected %0b, got %0b.", i, test_data[i], mosi);
            end

            $display("Bit %0d : %0b | PASS", i, mosi);

        end

        // Wait for transmission completion
        wait (done === 1'b1);

        if (busy !== 1'b0) begin
            $fatal(1, "FAIL: busy did not deassert.");
        end

        if (cs_n !== 1'b1) begin
            $fatal(1, "FAIL: Chip select did not deassert.");
        end

        if (sclk !== 1'b0) begin
            $fatal(1, "FAIL: SCLK did not return to idle LOW.");
        end

        $display("CS_N : %0b | PASS", cs_n);
        $display("busy : %0b | PASS", busy);
        $display("done : %0b | PASS", done);
        $display("----------------------------------------");

        // Allow the next transaction to start
        @(negedge clk);

    endtask

    initial begin

        reset_n = 1'b0;
        tx_start = 1'b0;
        tx_data = 8'h00;

        $dumpfile("spi_tx_tb.vcd");
        $dumpvars(0, spi_tx_tb);

        $display("\n========================================");
        $display("          SPI TX TESTBENCH");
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
        send_and_check(8'hA5);

        // Test second byte
        send_and_check(8'h3C);

        $display("\n========================================");
        $display("       SPI TX TEST PASSED");
        $display("========================================\n");

        #20;
        $finish;

    end

endmodule
