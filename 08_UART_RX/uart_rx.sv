
/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : uart_rx.sv
 * Description    : UART Receiver supporting 8N1 serial communication.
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

module uart_rx #(
    parameter int unsigned CLKS_PER_BIT = 10417
)(
    input  logic       clk,
    input  logic       reset_n,

    input  logic       rx,

    output logic [7:0] data_out,
    output logic       data_valid,
    output logic       busy,
    output logic       framing_error
);

    localparam int unsigned COUNTER_WIDTH = $clog2(CLKS_PER_BIT);

    localparam logic [COUNTER_WIDTH-1:0] LAST_CLK_COUNT = COUNTER_WIDTH'(CLKS_PER_BIT - 1);
    localparam logic [COUNTER_WIDTH-1:0] HALF_BIT_COUNT = COUNTER_WIDTH'(CLKS_PER_BIT / 2 - 1);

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

    // Synchronize asynchronous RX input
    logic rx_sync_1;
    logic rx_sync_2;

    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            rx_sync_1 <= 1'b1;
            rx_sync_2 <= 1'b1;
        end else begin
            rx_sync_1 <= rx;
            rx_sync_2 <= rx_sync_1;
        end
    end

    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state         <= IDLE;
            clk_count     <= '0;
            shift_reg     <= '0;
            bit_index     <= '0;
            data_out      <= '0;
            data_valid    <= 1'b0;
            busy          <= 1'b0;
            framing_error <= 1'b0;
        end else begin
            data_valid    <= 1'b0;
            framing_error <= 1'b0;

            case (state)

                IDLE: begin
                    clk_count <= '0;
                    busy      <= 1'b0;

                    if (rx_sync_2 == 1'b0) begin
                        busy      <= 1'b1;
                        state     <= START;
                    end
                end

                START: begin
                    if (clk_count == HALF_BIT_COUNT) begin
                        clk_count <= '0;

                        if (rx_sync_2 == 1'b0) begin
                            bit_index <= '0;
                            state     <= DATA;
                        end else begin
                            // False start bit detected
                            busy  <= 1'b0;
                            state <= IDLE;
                        end
                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                DATA: begin
                    if (clk_count == LAST_CLK_COUNT) begin
                        clk_count <= '0;
                        shift_reg[bit_index] <= rx_sync_2;

                        if (bit_index == 3'd7) begin
                            state <= STOP;
                        end else begin
                            bit_index <= bit_index + 1'b1;
                        end
                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                STOP: begin
                    if (clk_count == LAST_CLK_COUNT) begin
                        clk_count <= '0;
                        busy      <= 1'b0;
                        state     <= IDLE;

                        if (rx_sync_2 == 1'b1) begin
                            data_out   <= shift_reg;
                            data_valid <= 1'b1;
                        end else begin
                            framing_error <= 1'b1;
                        end
                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                default: begin
                    state     <= IDLE;
                    clk_count <= '0;
                    busy      <= 1'b0;
                end

            endcase
        end
    end

endmodule
