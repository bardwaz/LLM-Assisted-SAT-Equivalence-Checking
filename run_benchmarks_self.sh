#!/bin/bash

# Define the bit-widths
BIT_WIDTHS=(4 8 16 32 64)
OUTPUT_FILE="phase1_results.txt"

echo "CS525 Phase 1: Scalability Benchmark (Multiplier Miters)" > $OUTPUT_FILE
echo "========================================================" >> $OUTPUT_FILE

for bits in "${BIT_WIDTHS[@]}"; do
    echo "[*] Generating and running Miter for $bits-bit..."
    
    # 1. Dynamically generate the Miter Verilog file
    cat <<EOF > miter_${bits}_bit.v
module top_miter(
    input [${bits}-1:0] a,
    input [${bits}-1:0] b,
    output alarm
);
    wire [(${bits}*2)-1:0] out1, out2;

    // Instantiate two copies of the circuit
    circuit_1_${bits}_bit C1 (.a(a), .b(b), .Result(out1));
    circuit_1_${bits}_bit C2 (.a(a), .b(b), .Result(out2));

    // XOR the outputs. If different, alarm = 1 (SAT)
    assign alarm = |(out1 ^ out2);
endmodule
EOF

    # 2. Add the actual circuit module code to the bottom of the miter file
    cat benchmarks/circuit_1_${bits}_bit.v >> miter_${bits}_bit.v

    # 3. Run the C++ pipeline and log the time
    echo "Bit-width: $bits" >> $OUTPUT_FILE
    { time ./pipeline miter_${bits}_bit.v top_miter ; } 2>> $OUTPUT_FILE
    echo "--------------------------------------------------------" >> $OUTPUT_FILE
done

echo "[SUCCESS] Benchmarks complete. Check phase1_results.txt"