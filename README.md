# CS525 Phase 1: Group 28
Formal Equivalence Checking (FEC) baseline toolchain.

## Run
```bash
g++ pipeline.cpp -o pipeline
./run_benchmarks.sh
```
## Results
Adders: Success up to 64-bit (Linear).

Multipliers: Exponential blow-up / OOM at 16-bit+.
