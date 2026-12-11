/* ============================================================================
 * Project        : SystemVerilog Learning Projects
 * File           : spi.sv
 * Description    : Full-Duplex SPI Master supporting Modes 0, 1, 2 and 3.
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

module spi #(
    parameter int unsigned CLKS_PER_HALF_PERIOD = 2,
    parameter bit CPOL = 1'b0,
    parameter bit CPHA = 1'b0
)(
    input  logic       clk,
    input  logic       reset_n,

    // SPI Control Interface
    input  logic       tx_start,
    input  logic [7:0] tx_data,

    // SPI Physical Interface
    output logic       sclk,
    output logic       mosi,
    input  logic       miso,
    output logic       cs_n,

    // SPI Receive Interface
    output logic [7:0] rx_data,
    output logic       rx_valid,

    // SPI Status Interface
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

    logic [7:0] tx_shift;
    logic [7:0] rx_shift;

    logic [2:0] bit_index;
    logic [4:0] edge_count;

    logic last_bit_sampled;

    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state            <= IDLE;
            clk_count        <= '0;
            tx_shift         <= '0;
            rx_shift         <= '0;
            bit_index        <= '0;
            edge_count       <= '0;
            last_bit_sampled <= 1'b0;

            sclk             <= CPOL;
            mosi             <= 1'b0;
            cs_n             <= 1'b1;

            rx_data          <= '0;
            rx_valid         <= 1'b0;

            busy             <= 1'b0;
            done             <= 1'b0;
        end else begin
            rx_valid <= 1'b0;
            done     <= 1'b0;

            case (state)

                IDLE: begin
                    sclk      <= CPOL;
                    cs_n      <= 1'b1;
                    mosi      <= 1'b0;
                    busy      <= 1'b0;
                    clk_count <= '0;

                    if (tx_start) begin
                        tx_shift         <= tx_data;
                        rx_shift         <= '0;
                        bit_index        <= '0;
                        edge_count       <= '0;
                        last_bit_sampled <= 1'b0;

                        cs_n             <= 1'b0;
                        busy             <= 1'b1;

                        if (CPHA == 1'b0) begin
                            mosi <= tx_data[7];
                        end

                        state <= TRANSFER;
                    end
                end

                TRANSFER: begin
                    if (clk_count == LAST_CLK_COUNT) begin
                        clk_count <= '0;
                        sclk      <= ~sclk;

                        // Leading edge
                        if (edge_count[0] == 1'b0) begin

                            if (CPHA == 1'b0) begin
                                // Sample MISO on leading edge
                                rx_shift <= {rx_shift[6:0], miso};

                                if (bit_index == 3'd7) begin
                                    last_bit_sampled <= 1'b1;
                                end else begin
                                    bit_index <= bit_index + 1'b1;
                                end

                            end else begin
                                // Shift MOSI on leading edge
                                mosi     <= tx_shift[7];
                                tx_shift <= {tx_shift[6:0], 1'b0};
                            end

                        end else begin

                            if (CPHA == 1'b0) begin

                                // Complete after the final trailing edge
                                if (last_bit_sampled) begin
                                    rx_data  <= rx_shift;
                                    rx_valid <= 1'b1;
                                    done     <= 1'b1;
                                    busy     <= 1'b0;
                                    cs_n     <= 1'b1;
                                    state    <= IDLE;
                                end else begin
                                    // Shift MOSI on trailing edge
                                    mosi     <= tx_shift[6];
                                    tx_shift <= {tx_shift[6:0], 1'b0};
                                end

                            end else begin

                                // Sample MISO on trailing edge
                                rx_shift <= {rx_shift[6:0], miso};

                                if (bit_index == 3'd7) begin
                                    rx_data  <= {rx_shift[6:0], miso};
                                    rx_valid <= 1'b1;
                                    done     <= 1'b1;
                                    busy     <= 1'b0;
                                    cs_n     <= 1'b1;
                                    state    <= IDLE;
                                end else begin
                                    bit_index <= bit_index + 1'b1;
                                end

                            end

                        end

                        edge_count <= edge_count + 1'b1;

                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                default: begin
                    state            <= IDLE;
                    clk_count        <= '0;
                    tx_shift         <= '0;
                    rx_shift         <= '0;
                    bit_index        <= '0;
                    edge_count       <= '0;
                    last_bit_sampled <= 1'b0;

                    sclk             <= CPOL;
                    mosi             <= 1'b0;
                    cs_n             <= 1'b1;

                    busy             <= 1'b0;
                    rx_valid         <= 1'b0;
                    done             <= 1'b0;
                end

            endcase
        end
    end

endmodule
