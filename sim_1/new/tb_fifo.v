`timescale 1ns / 1ps

module tb_fifo_wrapper;

    // --------------------------------------------------------
    // 1. Inputs to Drive
    // --------------------------------------------------------
    reg clk_0;      // Write Clock
    reg rclk_0;     // Read Clock
    reg [7:0] wdata_0;
    
    reg wincr_0;    // Write Enable 
    reg wrst_0;     // Write Reset (Active Low)
    
    reg rincr_0;    // Read Enable
    reg rwst_0;     // Read Reset (Active Low)

    // --------------------------------------------------------
    // 2. Outputs to Monitor
    // --------------------------------------------------------
    wire [7:0] rdata_0;
    wire wfull_0;
    wire rempty_0;

    // --------------------------------------------------------
    // 3. Instantiate Your Wrapper
    // --------------------------------------------------------
    async_fifo_wrapper u_dut (
        .clk_0    (clk_0),
        .rclk_0   (rclk_0),
        .wdata_0  (wdata_0),
        .rdata_0  (rdata_0),
        .wfull_0  (wfull_0),
        .rempty_0 (rempty_0),
        
        .wincr_0  (wincr_0),
        .rincr_0  (rincr_0),
        .wrst_0   (wrst_0),
        .rwst_0   (rwst_0)
    );

    // --------------------------------------------------------
    // 4. Clock Generation
    // --------------------------------------------------------
    // Write Clock = 100 MHz (10ns period)
    initial clk_0 = 0;
    always #5 clk_0 = ~clk_0; 

    // Read Clock = 50 MHz (20ns period)
    initial rclk_0 = 0;
    always #10 rclk_0 = ~rclk_0; 

    // --------------------------------------------------------
    // 5. Test Procedure
    // --------------------------------------------------------
    integer i;
    
    initial begin
        // Waveform Setup (optional if using Vivado GUI, but good practice)
        $dumpfile("fifo_test.vcd");
        $dumpvars;

        // A. INITIALIZATION
        wdata_0 = 0;
        wincr_0 = 0; rincr_0 = 0;
        wrst_0 = 0;  rwst_0 = 0; // Assert Resets (Active Low = 0)
        
        $display("--- SIMULATION START ---");
        $display("--- RESETTING ---");
        #100; // Hold Reset for 100ns
        
        // Release Resets
        @(negedge clk_0) wrst_0 = 1; 
        @(negedge rclk_0) rwst_0 = 1;
        #50;

        // B. WRITE LOOP (Fill the FIFO)
        $display("--- WRITING DATA ---");
        // We will write 16 values (0x10, 0x11, 0x12...)
        for (i = 0; i < 16; i = i + 1) begin
            @(negedge clk_0); // Wait for Write Clock Edge
            if (!wfull_0) begin
                wdata_0 = i + 8'h10; // Generate data
                wincr_0 = 1;         // Enable Write
            end else begin
                $display("Warning: FIFO Full at index %0d", i);
                wincr_0 = 0; // Do not write
                i = i - 1;   // Retry this index next cycle
            end
        end
        
        @(negedge clk_0);
        wincr_0 = 0; // Stop Writing
        wdata_0 = 0;

        // C. WAIT FOR DATA TO CROSS DOMAINS
        // Data needs time to sync from Fast Domain to Slow Domain
        $display("--- WAITING FOR SYNCHRONIZERS ---");
        #200; 

        // D. READ LOOP (Empty the FIFO)
        $display("--- READING DATA ---");
        // Ensure Read Enable is OFF to start
        rincr_0 = 0;

        for (i = 0; i < 16; i = i + 1) begin
            // 1. Wait for FIFO to have data (Not Empty)
            //    We poll the clock until rempty goes low.
            while (rempty_0) @(posedge rclk_0);

            // 2. DATA IS VALID NOW! Capture it immediately.
            //    We verify the data sitting on the bus BEFORE we increment the pointer.
            rincr_0 = 1;
            #1; // Tiny delay to ensure stability
            $display("Time: %t | Read Data: %h (Expected: %h)", $time, rdata_0, (i + 8'h10));

            // 3. ACKNOWLEDGE: Pulse 'rincr' to consume this value and move to next
            
            @(posedge rclk_0); // Wait for the clock edge to actually move the pointer
            rincr_0 = 0;       // Turn off Read Enable
        end
        
        #100;
        $display("--- TEST COMPLETE ---");
        $finish;
    end

endmodule