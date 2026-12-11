/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : mux_2x1_tb.sv
 * Description    : Testbench for 2-to-1 Multiplexer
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

module mux_2x1_tb;

    logic a;
    logic b;
    logic sel;
    logic y;

    mux_2x1 dut (.a(a), .b(b), .sel(sel), .y(y));

    initial begin

        $dumpfile("mux_2x1_tb.vcd");
        $dumpvars(0, mux_2x1_tb);

        $display("==================================");
        $display("       2x1 MUX TESTBENCH");
        $display("==================================");
        $display(" A  B  SEL | Y");
        $display("----------------");

        for (int i = 0; i < 8; i++) begin
            {a, b, sel} = 3'(i);
            #10;

            $display(" %0b  %0b   %0b  | %0b", a, b, sel, y);
        end

        $display("----------------");
        $display("Simulation completed successfully.");

        $finish;

    end

endmodule
