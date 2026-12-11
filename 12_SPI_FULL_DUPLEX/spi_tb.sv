
/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : spi_tb.sv
 * Description    : Full-Duplex SPI Master Loopback Testbench.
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

module spi_tb;

    localparam int unsigned CLKS_PER_HALF_PERIOD = 2;

    localparam bit CPOL = 1'b0;
    localparam bit CPHA = 1'b0;

    logic clk;
    logic reset_n;

    // SPI Control Signals
    logic tx_start;
    logic [7:0] tx_data;

    // SPI Physical Signals
    logic sclk;
    logic mosi;
    logic miso;
    logic cs_n;

    // SPI Receive Signals
    logic [7:0] rx_data;
    logic rx_valid;

    // SPI Status Signals
    logic busy;
    logic done;

    // MOSI-to-MISO loopback
    assign miso = mosi;

    // SPI Master DUT
    spi #(.CLKS_PER_HALF_PERIOD(CLKS_PER_HALF_PERIOD), .CPOL(CPOL), .CPHA(CPHA)) dut (.clk(clk), .reset_n(reset_n), .tx_start(tx_start), .tx_data(tx_data), .sclk(sclk), .mosi(mosi), .miso(miso), .cs_n(cs_n), .rx_data(rx_data), .rx_valid(rx_valid), .busy(busy), .done(done));

    // 100 MHz system clock
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // SPI loopback test task
    task automatic send_and_check(input logic [7:0] test_data);

        // Prepare transmission
        @(negedge clk);
        tx_data  = test_data;
        tx_start = 1'b1;

        @(negedge clk);
        tx_start = 1'b0;

        // Check SPI busy status
        if (busy !== 1'b1) begin
            $fatal(1, "FAIL: SPI busy did not assert.");
        end

        if (cs_n !== 1'b0) begin
            $fatal(1, "FAIL: SPI chip select did not assert.");
        end

        $display("\nTransmitting: 0x%02X", test_data);

        // Wait for received data
        wait (rx_valid === 1'b1);

        // Sample results away from the active clock edge
        @(negedge clk);

        // Verify received data
        if (rx_data !== test_data) begin
            $fatal(1, "FAIL: Expected 0x%02X, received 0x%02X.", test_data, rx_data);
        end

        if (done !== 1'b1) begin
            $fatal(1, "FAIL: SPI done signal did not assert.");
        end

        if (busy !== 1'b0) begin
            $fatal(1, "FAIL: SPI busy did not deassert.");
        end

        if (cs_n !== 1'b1) begin
            $fatal(1, "FAIL: SPI chip select did not deassert.");
        end

        if (sclk !== CPOL) begin
            $fatal(1, "FAIL: SPI clock did not return to idle polarity.");
        end

        $display("Received      : 0x%02X | PASS", rx_data);
        $display("SPI Done      : %0b | PASS", done);
        $display("SPI Busy      : %0b | PASS", busy);
        $display("Chip Select   : %0b | PASS", cs_n);
        $display("SPI Clock     : %0b | PASS", sclk);
        $display("========================================");

        @(negedge clk);

    endtask

    initial begin

        reset_n  = 1'b0;
        tx_start = 1'b0;
        tx_data  = 8'h00;

        $dumpfile("spi_tb.vcd");
        $dumpvars(0, spi_tb);

        $display("\n========================================");
        $display("       FULL-DUPLEX SPI TESTBENCH");
        $display("========================================");
        $display("System Clock   : 100 MHz");
        $display("SPI Clock      : 25 MHz");
        $display("SPI Mode       : 0");
        $display("Clock Polarity : %0b", CPOL);
        $display("Clock Phase    : %0b", CPHA);
        $display("Data Bits      : 8");
        $display("Bit Order      : MSB First");
        $display("Mode           : Full Duplex");
        $display("Test           : MOSI-to-MISO Loopback");

        // Apply reset
        repeat (5) @(posedge clk);
        @(negedge clk);
        reset_n = 1'b1;

        // Verify SPI clock idle state
        if (sclk !== CPOL) begin
            $fatal(1, "FAIL: SPI clock idle polarity is incorrect.");
        end

        $display("SPI Clock Idle : %0b | PASS", sclk);

        // Test first byte
        send_and_check(8'hA5);

        // Test second byte
        send_and_check(8'h3C);

        // Test third byte
        send_and_check(8'h96);

        $display("\n========================================");
        $display("     FULL-DUPLEX SPI TEST PASSED");
        $display("========================================\n");

        #20;
        $finish;

    end

endmodule
