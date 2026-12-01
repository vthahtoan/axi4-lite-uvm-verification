`timescale 1ns/1ps

module sync_fifo (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        push_req,
    input  logic        pop_req,
    input  logic [31:0] wdata,
    output logic        push_accepted,
    output logic        pop_accepted,
    output logic [31:0] front_data
);

    logic [31:0] fifo_mem [0:15];
    logic [3:0]  wr_ptr, rd_ptr;
    logic [4:0]  fifo_count;

    assign push_accepted = push_req && (fifo_count < 5'd16);
    assign pop_accepted  = pop_req && (fifo_count != 5'd0);
    assign front_data    = fifo_mem[rd_ptr];

    //FIFO
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            fifo_count <= 5'd0;
            wr_ptr     <= 4'd0;
            rd_ptr     <= 4'd0;
        end else begin
            if (push_accepted) begin
                fifo_mem[wr_ptr] <= wdata;
                wr_ptr           <= wr_ptr + 1'b1;
            end

            if (pop_accepted) begin
                rd_ptr <= rd_ptr + 1'b1;
            end

            case ({push_accepted, pop_accepted})
                2'b10: fifo_count <= fifo_count + 1'b1;
                2'b01: fifo_count <= fifo_count - 1'b1;
                default: begin end
            endcase
        end
    end

endmodule
