#!/bin/bash

# Define the bit-widths
BIT_WIDTHS=(4 8 16 32)
OUTPUT_FILE="phase1_multiplier_equivalence.txt"

echo "CS525 Phase 1: Multiplier Equivalence Benchmark" > $OUTPUT_FILE
echo "===============================================" >> $OUTPUT_FILE

for bits in "${BIT_WIDTHS[@]}"; do
    echo "[*] Generating Miter for $bits-bit Multipliers..."
    
    # 1. Dynamically generate the Miter Verilog file
    cat <<EOF > miter_${bits}_bit.v
module top_miter(
    input [${bits}-1:0] A,
    input [${bits}-1:0] B,
    output alarm
);
    wire [(2*${bits})-1:0] out_shift, out_behav;

    // Use named mapping for absolute safety
    shiftaddmultiplier #(.WIDTH(${bits})) m1 (.A(A), .B(B), .product(out_shift));
    behavioral_multiplier #(.WIDTH(${bits})) m2 (.A(A), .B(B), .product(out_behav));

    // Miter XOR: If the products differ, alarm = 1 (SAT)
    assign alarm = |(out_shift ^ out_behav);
endmodule

// Behavioral Multiplier
module behavioral_multiplier(A, B, product);
    parameter WIDTH = 4;
    input  [WIDTH-1:0] A;
    input  [WIDTH-1:0] B;
    output [(2*WIDTH)-1:0] product;

    assign product = A * B;
endmodule
EOF

    # 2. Append the dataset file
    cat benchmarks/circuit_1_${bits}_bit.v >> miter_${bits}_bit.v

    # 3. THE NUCLEAR FIX: Strip ALL Windows characters from the combined file
    tr -d '\r' < miter_${bits}_bit.v > miter_clean.v
    mv miter_clean.v miter_${bits}_bit.v

    # 4. Run the C++ pipeline and log the time
    echo "Bit-width: $bits" >> $OUTPUT_FILE
    { time ./pipeline miter_${bits}_bit.v top_miter ; } 2>> $OUTPUT_FILE
    echo "-----------------------------------------------" >> $OUTPUT_FILE
done

echo "[SUCCESS] Benchmarks complete. Check phase1_multiplier_equivalence.txt"