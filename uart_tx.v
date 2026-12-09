module uart_tx(
    input  wire       clk,
    input  wire       reset,
    input  wire [7:0] data,
    input  wire       send,
    output reg        tx,
    output wire       busy
);
    parameter IDLE  = 2'd0,
              START = 2'd1,
              DATA  = 2'd2,
              STOP  = 2'd3;

    reg [7:0]  data_reg;
    reg [13:0] count;
    reg [2:0]  count2;
    reg [1:0]  state, next_state;

    wire baud_tick = (count == 14'd10416); // 100 MHz / 9600 = 10417 clocks
    assign busy    = (state != IDLE);
    
    
// baud-tick generator
   always@(posedge clk) begin
   if(reset || state == IDLE || baud_tick) count <= 0;
   else count <= count + 1'b1;
   end
   
   
   // 3-bit counter for DATA state
  always @(posedge clk) begin
    if (reset || state != DATA)
        count2 <= 3'd0;
    else if (baud_tick) begin
        if (count2 == 3'd7)
            count2 <= 3'd0;
        else
            count2 <= count2 + 1'b1;
    end
end
   
   
   // storing data
  always @(posedge clk) begin
    if (reset)
        data_reg <= 8'd0;
    else if ((state == IDLE || (state == STOP && baud_tick)) && send)
        data_reg <= data;
end
   
   // Combinational logic
   always@(*) begin
   next_state = state;
   tx = 1'b1;
   case(state) 
   IDLE: begin
               if(send) next_state = START;
               else next_state = IDLE;
         end
   START: begin
                tx = 1'b0;
                if(baud_tick) next_state = DATA;
                else next_state = START;
          end
   DATA: begin
                tx = data_reg[count2];
                if(baud_tick && count2 == 3'd7) next_state = STOP;
                else next_state = DATA;
         end
   STOP: begin
                tx = 1'b1;
                if(baud_tick) next_state = send ? START : IDLE;
                else next_state = STOP;
         end
   default: next_state = IDLE;
   endcase
   end
   
   
   //Sequential Logic
   always@(posedge clk) begin
   if(reset) state <= IDLE;
   else state <= next_state;
   end
   
   
endmodule
