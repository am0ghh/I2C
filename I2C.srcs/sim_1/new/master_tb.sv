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
    logic slave_sda_out = 1'b1;
    tri1 sda;
    tri1 scl;
    logic addr_check = 1'b1; //1 if address not received (false), 0 if address received (true)
    logic data_check = 1'b1; 
    reg [6:0] addr;
    reg [7:0] tx_data;
    reg [7:0] tx_buf;
    reg [6:0] addr_buf;
    reg [7:0] data_buf;
 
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
                $display("FAIL DATA CHECK: expected %b, got %b, buffer %b", expected, actual, addr_buf);
                data_check = 1'b1;
            end else if (expected === actual) begin
                $display("PASS DATA CHECK: %b", actual);
                data_check = 1'b0;
            end
        end
   endtask
   
   task automatic check_addr (input logic [6:0] expected, input logic [6:0] actual);
        begin
            if (expected !== actual) begin
                $display("FAIL ADDR CHECK: expected %b, got %b", expected, actual);
                addr_check = 1'b1;
            end else if (expected === actual) begin
                $display("PASS ADDR CHECK: %b", actual);
                addr_check = 1'b0;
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
        start = 1'b1;
        
        
       
        
        addr  = 7'b1010101;
        
        
        rw = 1'b0;
      
        tx_data = 8'b00001111;
        
        //#4000
        //start = 1'b0;
        
        
        wait (uut.state == uut.ADDR) begin
            start <= 1'b0;
            repeat (7) begin
                @(posedge scl);
                    addr_buf = addr_buf << 1;
                    addr_buf[0] = sda;
                    $display("ADDR: %b, MASTER BUF: %b, MASTER OUT: %b, SLAVE OUT: %b, SDA: %b",
         uut.addr, uut.addr_buf, uut.sda_out, slave_sda_out, sda);
            end
            
            check_addr(addr, addr_buf);
         
        end
        
        
        wait (uut.state == uut.ACK1) begin
            $display("Entering ACK1: SCL=%b, ADDR_CHECK=%b, SLAVE_SDA_OUT=%b",
         scl, addr_check, slave_sda_out);
            if (!scl) begin
                slave_sda_out = addr_check;
                //slave_sda_out = (addr === addr_buf) ? 1'b0 : 1'b1;
            end 
        end
        
        wait (uut.state == uut.DATA) begin
            slave_sda_out = 1'b1;
            if (!rw) begin //SIPO shift register
                repeat (8) begin
                    @(posedge scl);
                        data_buf = data_buf << 1;
                        data_buf[0] = sda;
                end
                
                check_data(tx_data, data_buf);
  
            end else begin
                repeat (8) begin
                    @(negedge scl);
                        slave_sda_out = data_buf[7];
                        data_buf  = data_buf << 1;
                    end
                end
                        
        end
        
        wait (uut.state == uut.ACK2) begin
            $display("Entering ACK2: SCL=%b, DATA_CHECK=%b, SLAVE_SDA_OUT=%b",
         scl, data_check, slave_sda_out);
            wait (!scl) begin
                slave_sda_out = 1'b1;
                //slave_sda_out = (addr === addr_buf) ? 1'b0 : 1'b1;
            end 
        
        end
        
        
        /**if (uut.state == uut.ADDR) begin
            if ((scl) && (uut.bit_count < 7)) begin
                addr_buf <= addr_buf << sda;
            end
            check_addr(addr, addr_buf);
            $display(addr_buf);
        end**/
        
        
       
        
    end
    
    assign sda = slave_sda_out ? 1'bz : 1'b0;
    
    
endmodule
