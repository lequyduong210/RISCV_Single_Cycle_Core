module mux2 (
    //input
    input  logic [31:0] I0,
    input  logic [31:0] I1,
    input  logic        sel,

    //output
    output logic [31:0] out
);

    assign out = sel ? I1 : I0;
    
endmodule
