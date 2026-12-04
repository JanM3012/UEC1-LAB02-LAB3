/* Copyright (C) 2025  AGH University of Krakow */

module counters_test;

localparam WIDTH = 4;
localparam INNER_MAX = 5;
localparam OUTER_MAX = 3;
/* Local variables and signals */

logic clk, rst_n;

logic [WIDTH-1:0] value_inner;
logic [WIDTH-1:0] value_outer;

logic enabled;

logic overflow;

/* Submodules placement */

counters #(
    .MAX_COUNT_INNER(INNER_MAX),
    .WIDTH_INNER(WIDTH),
    .MAX_COUNT_OUTER(OUTER_MAX),
    .WIDTH_OUTER(WIDTH)

) dut (
    .clk,
    .rst_n,
    .enabled,
    .overflow,
    .value_inner,
    .value_outer
);


/* Tasks and functions definitions */

task reset();
    for (int i = 0; i < 2; ++i) begin
        @(negedge clk);
        rst_n = i[0];
    end
endtask

task test_disabled_counters();
    enabled = 1'b0;

    reset();

    
    for (int i = 0; i < 20; ++i) begin
        assert (value_inner == 4'b0) else begin
            $error("value_inner: exp: %1d, rcv: %1d", 4'b0, value_inner);
        end
        assert (value_outer == 4'b0) else begin
            $error("value_outer: exp: %1d, rcv: %1d", 4'b0, value_outer);
        end
        assert (overflow == 1'b0) else begin
            $error("overflow: exp: %1d, rcv: %1d", 1'b0, overflow);
        end
        @(negedge clk);
    end

endtask

task test_enabled_counters();
    int exp_inner = 0;
    int exp_outer = 0;
    logic exp_overflow = 1'b0;
    logic exp_overflow_inner = 1'b0;

    
    enabled = 1'b1;

    reset();

   
    for (int i = 0; i < 20; ++i) begin
        assert (value_inner == exp_inner) else begin
            $error("value_inner: exp: %1d, rcv: %1d", exp_inner, value_inner);
        end
        assert (value_outer == exp_outer) else begin
            $error("value_outer: exp: %1d, rcv: %1d", exp_outer, value_outer);
        end
        assert (overflow == exp_overflow) else begin
            $error("overflow: exp: %1d, rcv: %1d", exp_overflow, overflow);
        end
        @(negedge clk);
        
        
        if (exp_overflow_inner) begin
            if (exp_outer == OUTER_MAX) begin
                exp_outer = 0;
                exp_overflow = 1'b1;
            end else begin
                exp_outer++;
            end
        end

        if (exp_inner == INNER_MAX) begin
            exp_inner = 0;
            exp_overflow_inner = 1'b1;
        end else begin
            exp_inner++;
            exp_overflow_inner = 1'b0;
        end
    end
endtask


/* Clock generation */

initial begin
    clk = 1'b0;

    forever begin
        clk = #5ns ~clk;
    end
end


/* Test */

initial begin
    rst_n = 1'b0;
    enabled = 1'b0;

    test_disabled_counters();
    test_enabled_counters();

    $finish;
end

endmodule
