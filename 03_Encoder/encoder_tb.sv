/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : encoder_tb.sv
 * Description    : Testbench for 4-to-2 Binary Encoder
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

module encoder_tb;

    logic [3:0] in;
    logic [1:0] out;

    encoder dut (.in(in), .out(out));

    initial begin

        $dumpfile("encoder_tb.vcd");
        $dumpvars(0, encoder_tb);

        $display("==================================");
        $display("       4-to-2 ENCODER TESTBENCH");
        $display("==================================");
        $display(" INPUT | OUTPUT");
        $display("----------------");

        for (int i = 0; i < 4; i++) begin
            in = 4'b0001 << i;
            #10;

            $display(" %04b  |  %02b", in, out);
        end

        $display("----------------");
        $display("Simulation completed successfully.");

        $finish;

    end

endmodule
