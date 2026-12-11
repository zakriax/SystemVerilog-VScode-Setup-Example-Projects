/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : logic_gates.sv
 * Description    : Combinational logic gate implementations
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
 
module logic_gates_tb;

    logic a;
    logic b;

    logic and_y;
    logic or_y;
    logic not_y;
    logic nand_y;
    logic nor_y;
    logic xor_y;
    logic xnor_y;

    // Device Under Test
    and_gate  u_and  (.a(a), .b(b), .y(and_y));
    or_gate   u_or   (.a(a), .b(b), .y(or_y));
    not_gate  u_not  (.a(a),          .y(not_y));
    nand_gate u_nand (.a(a), .b(b), .y(nand_y));
    nor_gate  u_nor  (.a(a), .b(b), .y(nor_y));
    xor_gate  u_xor  (.a(a), .b(b), .y(xor_y));
    xnor_gate u_xnor (.a(a), .b(b), .y(xnor_y));

    initial begin
        $dumpfile("logic_gates_tb.vcd");
        $dumpvars(0, logic_gates_tb);

        $display("A B | AND OR NOT NAND NOR XOR XNOR");
        $display("----------------------------------");

        for (int i = 0; i < 4; i++) begin
            {a, b} = i[1:0];
            #10;

            $display("%0b %0b |  %0b   %0b   %0b    %0b    %0b   %0b    %0b",
                     a, b, and_y, or_y, not_y,
                     nand_y, nor_y, xor_y, xnor_y);

            if (and_y !== (a & b) ||
                or_y !== (a | b) ||
                not_y !== (~a) ||
                nand_y !== (~(a & b)) ||
                nor_y !== (~(a | b)) ||
                xor_y !== (a ^ b) ||
                xnor_y !== (~(a ^ b))) begin

                $fatal(1, "Logic gate verification failed!");
            end
        end

        $display("----------------------------------");
        $display("All logic gate tests PASSED!");

        $finish;
    end

endmodule
