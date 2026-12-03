#!/usr/bin/env bash

#SBATCH -p instruction
#SBATCH -t 0-01:00:00
#SBATCH -J hw07-task1
#SBATCH -o task1.out
#SBATCH -e task1.err
#SBATCH --ntasks=1
#SBATCH -c 1
#SBATCH --mem=16G
#SBATCH --gpus-per-task=1

# HW07 task 1: tiled matmul for int, float and double.
#   Part b: n = 2^5 ... 2^14 at a fixed block_dim  -> task1_scaling.csv
#   Part c: several block_dim values at n = 2^14    -> task1_block_dim.csv
# task1 prints 9 lines: first, last, time (ms) for int, then float, then double.
# Each run becomes one CSV row.

# Load CUDA, the only module the assignment allows. Done before "set -u"
# because Lmod's module function can fail on unset variables; if the load
# fails, the environment you submitted from is used.
module load nvidia/cuda

set -euo pipefail

# Compile command from the assignment
nvcc task1.cu matmul.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task1

SCALING_BLOCK_DIM=16      # block_dim for the n sweep (part b)
BLOCK_DIMS="8 16 24 32"   # block_dim values tried at n = 2^14 (part c); 32 is the max

header="block_dim,n,int_first,int_last,int_ms,float_first,float_last,float_ms,double_first,double_last,double_ms"

# Run task1 once and print its 9 output lines as one CSV row
run() {
    local n=$1
    local bd=$2
    local out
    out=$(./task1 "$n" "$bd")
    echo "${bd},${n},$(paste -sd, <<< "$out")"
}

# Untimed warm-up so one-time startup cost doesn't land in the first data point
./task1 32 "$SCALING_BLOCK_DIM" > /dev/null

echo "$header" > task1_scaling.csv
for exp in $(seq 5 14); do
    n=$((1 << exp))
    run "$n" "$SCALING_BLOCK_DIM" >> task1_scaling.csv
    echo "scaling: n=${n} done"
done

echo "$header" > task1_block_dim.csv
for bd in $BLOCK_DIMS; do
    run $((1 << 14)) "$bd" >> task1_block_dim.csv
    echo "block_dim sweep: block_dim=${bd} done"
done

echo "Wrote task1_scaling.csv and task1_block_dim.csv"
