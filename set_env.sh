#!/bin/bash

# Add local CaDiCaL to PATH [cite: 447, 448]
export PATH="$(pwd)/tools/cadical/build:$PATH"

# Add local Berkeley ABC to PATH [cite: 450, 451]
export PATH="$(pwd)/tools/abc:$PATH"

# Add local Yosys (from OSS CAD Suite) to PATH [cite: 453, 454]
export PATH="$(pwd)/tools/oss-cad-suite/bin:$PATH"

echo "CS525 C++ Verification Environment Activated Successfully!"