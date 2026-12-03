#include "reduce.cuh"
#include <iostream>
#include <chrono>
#include <random>
#include <string>

// arff arff

int main(int argc, char **argv) {
  // Check command line arguments
  if (argc != 3) {
    std::cout << "./task2 <N> <threads_per_block>" << std::endl;
    return 1;
  }

  // Parse inputs
  int n = std::stoi(argv[1]);
  int threads_per_block = std::stoi(argv[2]);
  // threads_per_block must be a power of 2 (the kernel's halving loop needs it) and <= 1024
  if (n < 1 || threads_per_block < 1 || threads_per_block > 1024 ||
      (threads_per_block & (threads_per_block - 1)) != 0) {
    return 1;
  }

  // Get the current time for RNG
  const auto now = std::chrono::high_resolution_clock::now()
                  .time_since_epoch()
                  .count();
  // float
  {
    //RNGesus
    std::mt19937 gen(static_cast<std::mt19937::result_type>(now));
    std::uniform_real_distribution<float> dis1(-1.0f, 1.0f);

    // Output array: one partial sum per block of the first reduce_kernel call
    // (each block reduces 2 * threads_per_block elements)
    unsigned int first_blocks = (n + 2 * threads_per_block - 1) / (2 * threads_per_block);

    //allocate mem on device and host
    float *da, *dc, *ha;
    cudaMalloc((void**)&da, n * sizeof(float));
    cudaMalloc((void**)&dc, first_blocks * sizeof(float));

    ha = new float[n];

    for (int i = 0; i < n; ++i) {
        ha[i] = dis1(gen);
    }

    // Copy to device
    cudaMemcpy(da, ha, n * sizeof(float), cudaMemcpyHostToDevice);

    // Timer for kernel
    cudaEvent_t start;
    cudaEvent_t stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    cudaEventRecord(start);

    // reduce swaps da and dc as it goes; when it returns, da[0] holds the sum
    reduce(&da, &dc, n, threads_per_block);

    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    
    // Copy back just the sum
    float sum = 0.0f;
    cudaMemcpy(&sum, da, sizeof(float), cudaMemcpyDeviceToHost);

    float milliseconds = 0;
    cudaEventElapsedTime(&milliseconds, start, stop);
    
    // print the sum and the time taken
    std::cout << sum << std::endl << milliseconds << std::endl;


    // Free memory and clean up :3 
    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(da);
    cudaFree(dc);
    delete[] ha;
  }

  return 0;
} 