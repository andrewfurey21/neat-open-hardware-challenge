`include "neat_weights.vh"

module neat_decoder (
    input wire clk,
    input wire reset,
    input wire cfg_valid,
    output wire cfg_ready,
    input wire [15:0] cfg_addr,
    input wire [31:0] cfg_data,
    input wire ev_valid,
    output wire ev_ready,
    input wire [6:0] ev_ch,
    input wire tick,
    output wire out_valid,
    output wire [31:0] out_x,
    output wire [31:0] out_y,
    output wire clk_req
);
    localparam LATENTS = 16;
    localparam HIDDEN = 40;
    localparam DEEP = 24;
    localparam FEATURES = 64;
    localparam [6:0] FIRST_DEEP = FEATURES + HIDDEN;
    localparam LAST_READOUT = FEATURES + HIDDEN + DEEP - 1;

    localparam [2:0] WAIT_EVENTS = 0, SCAN_FEATURES = 1, SCAN_HIDDEN = 2, SCAN_DEEP = 3, EMIT = 4;
    reg [2:0] phase;
    reg [6:0] index;
    wire start_bin = phase == WAIT_EVENTS && tick;
    wire event_accepted = ev_valid && ev_ready;
    wire computing = phase == SCAN_FEATURES || phase == SCAN_HIDDEN || phase == SCAN_DEEP;

    assign cfg_ready = phase == WAIT_EVENTS;
    assign ev_ready = phase == WAIT_EVENTS;
    assign out_valid = phase == EMIT;
    assign clk_req = tick || phase != WAIT_EVENTS;

    // The image is loaded once. Its clock remains stopped during decoding.
    wire cfg_clk;
    neat_clock_gate config_gate(clk, cfg_valid && cfg_ready, cfg_clk);
    reg [31:0] projection_low [0:95];
    reg [31:0] projection_high [0:95];
    reg [15:0] readout [0:LAST_READOUT];
    always @(posedge cfg_clk) begin
        case (cfg_addr[15:8])
            8'h00: if (cfg_addr[7:0] < 96) projection_low[cfg_addr[6:0]] <= cfg_data;
            8'h01: if (cfg_addr[7:0] < 96) projection_high[cfg_addr[6:0]] <= cfg_data;
            8'h02: if (cfg_addr[7:0] <= LAST_READOUT) readout[cfg_addr[6:0]] <= cfg_data[15:0];
            default: ;
        endcase
    end

    wire [63:0] input_row = {projection_high[ev_ch], projection_low[ev_ch]};
    wire event_clk, filter_clk, output_clk;
    neat_clock_gate event_gate(clk, reset || start_bin || event_accepted, event_clk);
    neat_clock_gate filter_gate(clk, reset || start_bin, filter_clk);
    neat_clock_gate output_gate(clk, reset || start_bin || computing, output_clk);
    wire signed [23:0] low2 [0:LATENTS-1];
    wire signed [23:0] low3 [0:LATENTS-1];
    wire signed [23:0] low5 [0:LATENTS-1];
    wire signed [23:0] low7 [0:LATENTS-1];
    wire signed [23:0] low10 [0:LATENTS-1];

    genvar channel;
    generate for (channel = 0; channel < LATENTS; channel = channel + 1) begin : bank
        reg signed [10:0] event_sum;
        wire signed [3:0] event_weight = input_row[4*channel +: 4];
        wire signed [10:0] extended_weight = {{7{event_weight[3]}}, event_weight};

        always @(posedge event_clk) begin
            if (reset || start_bin)
                event_sum <= 0;
            else
                event_sum <= event_sum + extended_weight;
        end

        neat_trace #(.SHIFT(2)) stage2(filter_clk, reset, event_sum, low2[channel]);
        neat_trace #(.SHIFT(3)) stage3(filter_clk, reset, event_sum, low3[channel]);
        neat_trace #(.SHIFT(5)) stage5(filter_clk, reset, event_sum, low5[channel]);
        neat_trace #(.SHIFT(7)) stage7(filter_clk, reset, event_sum, low7[channel]);
        neat_trace #(.SHIFT(10)) stage10(filter_clk, reset, event_sum, low10[channel]);
    end endgenerate

    reg signed [23:0] band;
    wire [3:0] latent_index = index[3:0];
    always @* begin
        case (index[5:4])
            2'd0: band = low2[latent_index] - low5[latent_index];
            2'd1: band = (low3[latent_index] - low7[latent_index]) <<< 1;
            2'd2: band = (low5[latent_index] - low10[latent_index]) <<< 2;
            2'd3: band = (low7[latent_index] - low10[latent_index]) <<< 3;
        endcase
    end
    wire signed [23:0] rounded_band = (band + 24'sd4) >>> 3;
    wire signed [7:0] feature = rounded_band > 127 ? 8'sd127 :
                                rounded_band < -128 ? -8'sd128 : rounded_band[7:0];

    // A single feature is broadcast per clock cycle. Each hidden unit holds
    // one dot-product accumulator and is clocked only for a nonzero term.
    wire [4*HIDDEN-1:0] hidden_row;
    neat_hidden_row hidden_weights(index[5:0], hidden_row);
    wire signed [7:0] activations [0:HIDDEN-1];
    genvar unit_id;
    generate for (unit_id = 0; unit_id < HIDDEN; unit_id = unit_id + 1) begin : hidden_unit
        reg signed [16:0] accumulator;
        wire signed [3:0] coefficient = hidden_row[4*unit_id +: 4];
        wire signed [11:0] term = feature * coefficient;
        wire signed [16:0] extended_term = {{5{term[11]}}, term};
        wire hidden_clk;
        neat_clock_gate hidden_gate(
            clk, reset || start_bin || (phase == SCAN_FEATURES && feature != 0 && coefficient != 0), hidden_clk
        );
        always @(posedge hidden_clk) begin
            if (reset || start_bin)
                accumulator <= 0;
            else
                accumulator <= accumulator + extended_term;
        end
        wire signed [16:0] rounded = (accumulator + 17'sd8) >>> 4;
        assign activations[unit_id] = rounded <= 0 ? 8'sd0 :
                                      rounded > 127 ? 8'sd127 : rounded[7:0];
    end endgenerate

    wire signed [7:0] first_activation = activations[index[5:0]];
    wire [4*DEEP-1:0] deep_row;
    neat_deep_row deep_weights(index[5:0], deep_row);
    wire signed [7:0] deep_activations [0:DEEP-1];
    genvar deep_id;
    generate for (deep_id = 0; deep_id < DEEP; deep_id = deep_id + 1) begin : deep_unit
        reg signed [16:0] accumulator;
        wire signed [3:0] coefficient = deep_row[4*deep_id +: 4];
        wire signed [11:0] term = first_activation * coefficient;
        wire signed [16:0] extended_term = {{5{term[11]}}, term};
        wire deep_clk;
        neat_clock_gate deep_gate(
            clk, reset || start_bin || (phase == SCAN_HIDDEN && first_activation != 0 && coefficient != 0), deep_clk
        );
        always @(posedge deep_clk) begin
            if (reset || start_bin)
                accumulator <= 0;
            else
                accumulator <= accumulator + extended_term;
        end
        wire signed [16:0] rounded = (accumulator + 17'sd8) >>> 4;
        assign deep_activations[deep_id] = rounded <= 0 ? 8'sd0 :
                                            rounded > 127 ? 8'sd127 : rounded[7:0];
    end endgenerate

    wire [6:0] deep_index = index - FIRST_DEEP;
    wire signed [7:0] read_value = phase == SCAN_FEATURES ? feature :
                                   phase == SCAN_HIDDEN ? first_activation : deep_activations[deep_index[4:0]];
    wire [15:0] read_word = readout[index];
    wire signed [15:0] product_x = read_value * $signed(read_word[7:0]);
    wire signed [15:0] product_y = read_value * $signed(read_word[15:8]);
    wire signed [23:0] extended_x = {{8{product_x[15]}}, product_x};
    wire signed [23:0] extended_y = {{8{product_y[15]}}, product_y};
    reg signed [23:0] velocity_x, velocity_y;
    assign out_x = {{8{velocity_x[23]}}, velocity_x};
    assign out_y = {{8{velocity_y[23]}}, velocity_y};
    always @(posedge output_clk) begin
        if (reset || start_bin) begin
            velocity_x <= 0;
            velocity_y <= 0;
        end else begin
            velocity_x <= velocity_x + extended_x;
            velocity_y <= velocity_y + extended_y;
        end
    end

    always @(posedge clk) begin
        if (reset) begin
            phase <= WAIT_EVENTS;
            index <= 0;
        end else begin
            case (phase)
                WAIT_EVENTS: if (tick) begin
                    phase <= SCAN_FEATURES;
                    index <= 0;
                end
                SCAN_FEATURES: begin
                    index <= index + 1'b1;
                    if (index == FEATURES - 1)
                        phase <= SCAN_HIDDEN;
                end
                SCAN_HIDDEN: begin
                    index <= index + 1'b1;
                    if (index == FIRST_DEEP - 1'b1)
                        phase <= SCAN_DEEP;
                end
                SCAN_DEEP: if (index == LAST_READOUT)
                    phase <= EMIT;
                else
                    index <= index + 1'b1;
                EMIT: phase <= WAIT_EVENTS;
                default: phase <= WAIT_EVENTS;
            endcase
        end
    end
endmodule

module neat_trace #(
    parameter integer SHIFT = 2
) (
    input wire clk,
    input wire reset,
    input wire signed [10:0] drive,
    output wire signed [23:0] normalised
);
    // With drive bounded by 96 signed 4-bit weights, 11 + 3 + SHIFT
    // signed bits contain both the accumulated value and the retained fraction.
    reg signed [13+SHIFT:0] state;
    wire signed [13+SHIFT:0] scaled_drive = {{SHIFT{drive[10]}}, drive, 3'b000};
    wire signed [13+SHIFT:0] leak = state >>> SHIFT;
    wire signed [13+SHIFT:0] next_state = state - leak + scaled_drive;
    assign normalised = {{(10-SHIFT){leak[13+SHIFT]}}, leak};

    always @(posedge clk) begin
        if (reset)
            state <= 0;
        else
            state <= next_state;
    end
endmodule

module neat_clock_gate(input wire CLK, input wire EN, output wire GCLK);
`ifdef NEAT_SYNTH
    sky130_fd_sc_hd__dlclkp_1 gate_cell(.CLK(CLK), .GATE(EN), .GCLK(GCLK));
`else
    reg enable_latched;
    always @(CLK or EN) if (!CLK) enable_latched <= EN;
    assign GCLK = CLK & enable_latched;
`endif
endmodule
