/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : half_adder_tb.sv
 * Description    : Testbench for Half Adder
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

module half_adder_tb;

    logic a;
    logic b;
    logic sum;
    logic carry;

    half_adder dut (.a(a), .b(b), .sum(sum), .carry(carry));

    initial begin

        $dumpfile("half_adder_tb.vcd");
        $dumpvars(0, half_adder_tb);

        $display("==================================");
        $display("       HALF ADDER TESTBENCH");
        $display("==================================");
        $display(" A  B | SUM CARRY");
        $display("------------------");

        for (int i = 0; i < 4; i++) begin
            {a, b} = 2'(i);
            #10;

            $display(" %0b  %0b |  %0b    %0b", a, b, sum, carry);
        end

        $display("------------------");
        $display("Simulation completed successfully.");

        $finish;

    end

endmodule
