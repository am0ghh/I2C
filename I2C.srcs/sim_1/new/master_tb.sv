`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/31/2026 03:24:34 PM
// Design Name: 
// Module Name: master_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module master_tb;
    logic clk = 0;
    logic rst = 0;
    logic locked = 0;
    logic start = 0;
    //logic Din = 0;
    logic rw = 0;
    tri1 sda;
    tri1 scl;
    reg [6:0] addr;
    reg [7:0] tx_data;
    reg [7:0] tx_buf;
    reg [6:0] addr_buf;
 
    master uut(
        .clk(clk),
        .rst(rst),
        .sda(sda),
        .scl(scl),
        .locked(locked),
        .addr(addr),
        .start(start),
        .rw(rw),
        .tx_data(tx_data)
        
        
        //.Din(Din)
    );
    
    task automatic check_data (input logic [7:0] expected, input logic [7:0] actual);
        begin
            if (expected !== actual) begin
                $display("FAIL: expected %b, got %b", expected, actual);
            end else if (expected == actual) begin
                $display("PASS: %b", actual);
            end
        end
   endtask
   
   task automatic check_addr (input logic [6:0] expected, input logic [6:0] actual);
        begin
            if (expected !== actual) begin
                $display("FAIL: expected %b, got %b", expected, actual);
            end else if (expected == actual) begin
                $display("PASS: %b", actual);
            end
                
        
        
        
        end
   endtask
    
    //providing an input clock signal of 40 MHz
    always begin
        #12.5 clk = ~clk;
    end
    
    initial begin
        clk = 0;
        rst = 1;
        start = 0;
        
        #4000 rst = 0;
        
        #4000;
        
        
        addr  = 7'b1010101;
        
        start = 1'b1;
        rw = 1'b0;
      
        tx_data = 8'b10101010;
        
        
        
        
        wait (uut.state == uut.ADDR) begin
            repeat (7) begin
                @(posedge scl);
                    addr_buf = addr_buf << 1;
                    addr_buf[0] = sda;
            end
            
            check_addr(addr, addr_buf);
        
        
        end
        
        
        
        /**if (uut.state == uut.ADDR) begin
            if ((scl) && (uut.bit_count < 7)) begin
                addr_buf <= addr_buf << sda;
            end
            check_addr(addr, addr_buf);
            $display(addr_buf);
        end**/
        
        
        //for later: test for address NACK!
        
    end
    
    
    
    
endmodule
