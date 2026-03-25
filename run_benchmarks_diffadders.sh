#!/bin/bash

# Define the bit-widths
BIT_WIDTHS=(4 8 16 32 64)
OUTPUT_FILE="phase1_adder_equivalence.txt"

echo "CS525 Phase 1: RCA vs CLA Equivalence Benchmark" > $OUTPUT_FILE
echo "===============================================" >> $OUTPUT_FILE

for bits in "${BIT_WIDTHS[@]}"; do
    echo "[*] Generating Miter for $bits-bit (RCA vs CLA)..."
    
    # 1. Dynamically generate the Miter Verilog file
    cat <<EOF > miter_${bits}_bit.v
module top_miter(
    input [${bits}-1:0] A,
    input [${bits}-1:0] B,
    input carryin,
    output alarm
);
    wire [${bits}-1:0] out_rca, out_cla;
    wire cout_rca, cout_cla;

    // Instantiate using Positional Mapping to ignore port name changes
    ripplecarryadder #(.WIDTH(${bits})) rca (A, B, carryin, out_rca, cout_rca);
    carrylookaheadadder #(.WIDTH(${bits})) cla (A, B, carryin, out_cla, cout_cla);

    // Miter XOR
    assign alarm = (out_rca != out_cla) || (cout_rca != cout_cla);
endmodule
EOF

    # 2. Append circuit_2
    cat benchmarks/circuit_2_${bits}_bit.v >> miter_${bits}_bit.v

    # 3. Run the C++ pipeline and log the time
    echo "Bit-width: $bits" >> $OUTPUT_FILE
    { time ./pipeline miter_${bits}_bit.v top_miter ; } 2>> $OUTPUT_FILE
    echo "-----------------------------------------------" >> $OUTPUT_FILE
done

echo "[SUCCESS] Benchmarks complete. Check phase1_adder_equivalence.txt"