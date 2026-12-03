#!/usr/bin/env bash

#SBATCH -p instruction
#SBATCH -t 0-00:30:00
#SBATCH -J hw07-task2
#SBATCH -o task2.out
#SBATCH -e task2.err
#SBATCH --ntasks=1
#SBATCH -c 1
#SBATCH --mem=16G
#SBATCH --gpus-per-task=1

# HW07 task 2: reduction scaling study.
# Runs N = 2^10 ... 2^30 for two threads_per_block values and writes one CSV row
# per run to task2_results.csv: threads_per_block,N,sum,time_ms
# task2 prints 2 lines: the sum, then the time in ms.
# Memory: at N = 2^30 the host input array alone is 4 GB.

# Load CUDA, the only module the assignment allows. Done before "set -u"
# because Lmod's module function can fail on unset variables; if the load
# fails, the environment you submitted from is used.
module load nvidia/cuda

set -euo pipefail

# Compile command from the assignment
nvcc task2.cu reduce.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task2

# 1024 is required; 256 is the second value of our choice. Keep both powers of 2,
# since the halving loop in the Reduction #4 kernel assumes it.
TPB_VALUES="1024 256"

# Untimed warm-up so one-time startup cost doesn't land in the first data point
./task2 1024 1024 > /dev/null

echo "threads_per_block,N,sum,time_ms" > task2_results.csv
for tpb in $TPB_VALUES; do
    for exp in $(seq 10 30); do
        N=$((1 << exp))

        # task2 prints two lines: the sum, then the time in ms
        out=$(./task2 "$N" "$tpb")
        echo "${tpb},${N},$(paste -sd, <<< "$out")" >> task2_results.csv
        echo "tpb=${tpb} N=${N} done"
    done
done

echo "Wrote task2_results.csv"
