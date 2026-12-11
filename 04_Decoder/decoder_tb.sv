/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : decoder_tb.sv
 * Description    : Testbench for 2-to-4 Binary Decoder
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

module decoder_tb;

    logic [1:0] in;
    logic [3:0] out;

    decoder dut (.in(in), .out(out));

    initial begin

        $dumpfile("decoder_tb.vcd");
        $dumpvars(0, decoder_tb);

        $display("==================================");
        $display("      2-to-4 DECODER TESTBENCH");
        $display("==================================");
        $display(" INPUT | OUTPUT");
        $display("----------------");

        for (int i = 0; i < 4; i++) begin
            in = 2'(i);
            #10;

            $display("  %02b  |  %04b", in, out);
        end

        $display("----------------");
        $display("Simulation completed successfully.");

        $finish;

    end

endmodule
