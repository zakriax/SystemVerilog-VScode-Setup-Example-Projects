/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : spi_tx.sv
 * Description    : SPI Master Transmitter supporting SPI Modes 0-3.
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

module spi_tx #(
    parameter int unsigned CLKS_PER_HALF_PERIOD = 2,
    parameter bit CPOL = 1'b0,
    parameter bit CPHA = 1'b0
)(
    input  logic       clk,
    input  logic       reset_n,

    input  logic       tx_start,
    input  logic [7:0] tx_data,

    output logic       sclk,
    output logic       mosi,
    output logic       cs_n,

    output logic       busy,
    output logic       done
);

    localparam int unsigned COUNTER_WIDTH = (CLKS_PER_HALF_PERIOD <= 1) ? 1 : $clog2(CLKS_PER_HALF_PERIOD);

    localparam logic [COUNTER_WIDTH-1:0] LAST_CLK_COUNT = COUNTER_WIDTH'(CLKS_PER_HALF_PERIOD - 1);

    typedef enum logic {
        IDLE,
        TRANSFER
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

            sclk      <= CPOL;
            mosi      <= 1'b0;
            cs_n      <= 1'b1;

            busy      <= 1'b0;
            done      <= 1'b0;
        end else begin
            done <= 1'b0;

            case (state)

                IDLE: begin
                    sclk      <= CPOL;
                    cs_n      <= 1'b1;
                    busy      <= 1'b0;
                    clk_count <= '0;

                    if (tx_start) begin
                        shift_reg <= tx_data;
                        bit_index <= 3'd7;

                        sclk      <= CPOL;
                        cs_n      <= 1'b0;
                        busy      <= 1'b1;

                        if (CPHA == 1'b0) begin
                            mosi <= tx_data[7];
                        end

                        state <= TRANSFER;
                    end
                end

                TRANSFER: begin
                    if (clk_count == LAST_CLK_COUNT) begin
                        clk_count <= '0;

                        // Leading SCLK edge
                        if (sclk == CPOL) begin
                            sclk <= ~sclk;

                            if (CPHA == 1'b1) begin
                                mosi <= shift_reg[7];
                            end

                        end

                        // Trailing SCLK edge
                        else begin
                            sclk <= CPOL;

                            if (bit_index == 3'd0) begin
                                cs_n <= 1'b1;
                                busy <= 1'b0;
                                done <= 1'b1;
                                state <= IDLE;
                            end else begin
                                bit_index <= bit_index - 1'b1;
                                shift_reg <= {shift_reg[6:0], 1'b0};

                                if (CPHA == 1'b0) begin
                                    mosi <= shift_reg[6];
                                end
                            end
                        end

                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                default: begin
                    state     <= IDLE;
                    clk_count <= '0;
                    sclk      <= CPOL;
                    mosi      <= 1'b0;
                    cs_n      <= 1'b1;
                    busy      <= 1'b0;
                end

            endcase
        end
    end

endmodule
