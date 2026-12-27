`timescale 1ns / 1ps

module tb_traffic_light;
    // Testbench signals
    reg        clk;
    reg        reset;
    wire [2:0] main;
    wire [2:0] side;

    // Connect (instantiate) our FSM module
    traffic_light_fsm dut (
        .clk(clk),
        .reset(reset),
        .main(main),
        .side(side)
    );

    // Generate a clock with a 10ns period (flips every 5ns)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Run simulation and save waveforms
    initial begin
        $dumpfile("traffic_light.vcd"); // Name of waveform file
        $dumpvars(0, tb_traffic_light); // Record ALL signals (including internal state/timer)

        // Apply active-high reset for 2 clock cycles (20ns)
        reset = 1;
        #20;
        reset = 0;

        // One full cycle = (5 + 2 + 5 + 2) = 14 clock cycles = 140ns
        // Run for 300ns to show more than 2 full cycles
        #300;

        $finish; // Stop simulation
    end
endmodule