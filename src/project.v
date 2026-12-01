module mux(
    input [1:0] sel,
    input a,
    input b,
    input c,
    input d,
    output reg out

);



always @(*) begin 
    case (sel)
        2'd0: out = a;
        2'd1: out = b;
        2'd2: out = c;
        2'd3: out = d;
        default: out = 1'b0;
    endcase
end
endmodule

module tt_um_eshooper2008_mux (
    input  [7:0] ui_in,
    output [7:0] uo_out,
    input  [7:0] uio_in,
    output [7:0] uio_out,
    output [7:0] uio_oe,
    input        ena,
    input        clk,
    input        rst_n
);

assign uio_oe      = 8'd0;
assign uio_out     = 8'd0;
assign uo_out[7:1] = 7'd0;

mux mux_inst(
    .sel(ui_in[5:4]),
    .a(ui_in[0]),
    .b(ui_in[1]),
    .c(ui_in[2]),
    .d(ui_in[3]),
    .out(uo_out[0])
);

endmodule
