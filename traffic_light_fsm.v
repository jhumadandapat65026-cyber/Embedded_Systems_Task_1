module traffic_light_fsm (
    input  wire       clk,    // Clock signal
    input  wire       reset,  // Active-high reset
    output reg  [2:0] main,   // Main road lights: {Red, Yellow, Green}
    output reg  [2:0] side    // Side road lights: {Red, Yellow, Green}
);

    // 1. Name the 4 states using 2-bit binary numbers
    localparam S_MAIN_GREEN  = 2'b00;
    localparam S_MAIN_YELLOW = 2'b01;
    localparam S_SIDE_GREEN  = 2'b10;
    localparam S_SIDE_YELLOW = 2'b11;

    // 2. Define scaled-down durations (Green > Yellow)
    localparam GREEN_CYCLES  = 5;
    localparam YELLOW_CYCLES = 2;

    // 3. Internal registers (memory) for state and cycle counter
    reg [1:0] state;
    reg [3:0] timer; // 4-bit counter (can count from 0 to 15)

    // 4. Sequential Logic: Updates state & timer on every rising clock edge
    always @(posedge clk) begin
        if (reset) begin
            state <= S_MAIN_GREEN;
            timer <= 4'd0;
        end else begin
            case (state)
                S_MAIN_GREEN: begin
                    if (timer == GREEN_CYCLES - 1) begin
                        state <= S_MAIN_YELLOW;
                        timer <= 4'd0;
                    end else begin
                        timer <= timer + 4'd1;
                    end
                end

                S_MAIN_YELLOW: begin
                    if (timer == YELLOW_CYCLES - 1) begin
                        state <= S_SIDE_GREEN;
                        timer <= 4'd0;
                    end else begin
                        timer <= timer + 4'd1;
                    end
                end

                S_SIDE_GREEN: begin
                    if (timer == GREEN_CYCLES - 1) begin
                        state <= S_SIDE_YELLOW;
                        timer <= 4'd0;
                    end else begin
                        timer <= timer + 4'd1;
                    end
                end

                S_SIDE_YELLOW: begin
                    if (timer == YELLOW_CYCLES - 1) begin
                        state <= S_MAIN_GREEN;
                        timer <= 4'd0;
                    end else begin
                        timer <= timer + 4'd1;
                    end
                end

                default: begin
                    state <= S_MAIN_GREEN;
                    timer <= 4'd0;
                end
            endcase
        end
    end

    // 5. Output Logic (Moore): Outputs depend ONLY on 'state'
    always @(*) begin
        case (state)
            S_MAIN_GREEN:  begin main = 3'b001; side = 3'b100; end // Main G, Side R
            S_MAIN_YELLOW: begin main = 3'b010; side = 3'b100; end // Main Y, Side R
            S_SIDE_GREEN:  begin main = 3'b100; side = 3'b001; end // Main R, Side G
            S_SIDE_YELLOW: begin main = 3'b100; side = 3'b010; end // Main R, Side Y
            default:       begin main = 3'b001; side = 3'b100; end
        endcase
    end

endmodule