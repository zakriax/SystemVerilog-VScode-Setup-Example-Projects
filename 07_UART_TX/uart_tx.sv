
/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : uart_tx.sv
 * Description    : UART Transmitter supporting 8N1 serial communication.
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

module uart_tx #(
    parameter int unsigned CLKS_PER_BIT = 10417
)(
    input  logic       clk,
    input  logic       reset_n,

    input  logic       tx_start,
    input  logic [7:0] tx_data,

    output logic       tx,
    output logic       busy,
    output logic       done
);

    localparam int unsigned COUNTER_WIDTH = $clog2(CLKS_PER_BIT);
    localparam logic [COUNTER_WIDTH-1:0] LAST_CLK_COUNT = COUNTER_WIDTH'(CLKS_PER_BIT - 1);

    typedef enum logic [1:0] {
        IDLE,
        START,
        DATA,
        STOP
    } state_t;

    state_t state;

    logic [COUNTER_WIDTH-1:0] clk_count;
    logic [7:0] shift_reg;
    logic [2:0] bit_index;

    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state     <= IDLE;
            clk_count <= '0;
            shift_reg <= '0;
            bit_index <= '0;
            tx        <= 1'b1;
            busy      <= 1'b0;
            done      <= 1'b0;
        end else begin
            done <= 1'b0;

            case (state)

                IDLE: begin
                    tx        <= 1'b1;
                    busy      <= 1'b0;
                    clk_count <= '0;

                    if (tx_start) begin
                        shift_reg <= tx_data;
                        bit_index <= '0;
                        busy      <= 1'b1;
                        tx        <= 1'b0;
                        state     <= START;
                    end
                end

                START: begin
                    if (clk_count == LAST_CLK_COUNT) begin
                        clk_count <= '0;
                        tx        <= shift_reg[0];
                        state     <= DATA;
                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                DATA: begin
                    if (clk_count == LAST_CLK_COUNT) begin
                        clk_count <= '0;

                        if (bit_index == 3'd7) begin
                            tx    <= 1'b1;
                            state <= STOP;
                        end else begin
                            bit_index <= bit_index + 1'b1;
                            shift_reg <= {1'b0, shift_reg[7:1]};
                            tx        <= shift_reg[1];
                        end
                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                STOP: begin
                    if (clk_count == LAST_CLK_COUNT) begin
                        clk_count <= '0;
                        busy      <= 1'b0;
                        done      <= 1'b1;
                        state     <= IDLE;
                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                default: begin
                    state     <= IDLE;
                    clk_count <= '0;
                    tx        <= 1'b1;
                    busy      <= 1'b0;
                end

            endcase
        end
    end

endmodule
