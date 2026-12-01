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
