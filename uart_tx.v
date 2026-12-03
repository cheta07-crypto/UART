module uart_tx(
input clk,
input reset,
input [7:0] data,
input start,
output reg tx
);
parameter IDLE = 0,star=1,s0=2,s1=3,s2=4,s3=5,s4=6,s5=7,s6=8,s7=9,stop=10;
reg [3:0] state,next_state;
always@(*) begin
tx = 1'b1;
case(state) 
IDLE: next_state = start ? star : IDLE;

star: begin
           tx = 1'b0;
           next_state = s0;
      end
      
 s0: begin
          tx = data[0];
          next_state = s1;
     end
     
     s1: begin
          tx = data[1];
          next_state = s2;
     end
     
     s2: begin
          tx = data[2];
          next_state = s3;
     end
     
     s3: begin
          tx = data[3];
          next_state = s4;
     end
     
     s4: begin
          tx = data[4];
          next_state = s5;
     end
     
     s5: begin
          tx = data[5];
          next_state = s6;
     end
     
     s6: begin
          tx = data[6];
          next_state = s7;
     end
     
     s7: begin
          tx = data[7];
          next_state = stop;
     end
     
     stop: begin
     tx = 1'b1;
     next_state = start ? star : IDLE;
     end
     endcase
end

always@(posedge clk) begin
if (reset) state <= IDLE;
else state <= next_state;
end
endmodule