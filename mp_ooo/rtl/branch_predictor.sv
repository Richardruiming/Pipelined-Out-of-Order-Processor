// module branch_predictor #(
//     parameter NUM_ENTRIES = 64
 
// ) (
//     input  logic clk,
//     input  logic rst,
//     input  logic branch_valid, // this means it is a branch instr, we need to do prediction
//     input  logic [31:0]      pc,
//     output logic branch_prediction
// );

//     logic [6:0] two_bit_counter [0:NUM_ENTRIES-1]; // 5 bits for pc index, last 2 bits for the counter
//     logic [6:0] new_entry;

//     always_comb begin  
//         branch_prediction = 1'bx;
//         two_bit_counter = 'x;
//         if (branch_valid) begin
//             for (integer i = 0; i < NUM_ENTRIES; i++) begin
//                 if (two_bit_counter[i][6:2] == pc[4:0]) begin
//                     branch_prediction = two_bit_counter[1];
//                 end
//             end
//         end
//     end

// endmodule