/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : full_adder_tb.sv
 * Description    : Testbench for Full Adder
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

module full_adder_tb;

    logic a;
    logic b;
    logic cin;
    logic sum;
    logic cout;

    full_adder dut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    initial begin

        $dumpfile("full_adder_tb.vcd");
        $dumpvars(0, full_adder_tb);

        $display("==================================");
        $display("       FULL ADDER TESTBENCH");
        $display("==================================");
        $display(" A  B  CIN | SUM COUT");
        $display("---------------------");

        for (int i = 0; i < 8; i++) begin
            {a, b, cin} = 3'(i);
            #10;

            $display(" %0b  %0b   %0b  |  %0b    %0b", a, b, cin, sum, cout);
        end

        $display("---------------------");
        $display("Simulation completed successfully.");

        $finish;

    end

endmodule
