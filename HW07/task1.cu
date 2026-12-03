#include "matmul.cuh"
#include <iostream>
#include <chrono>
#include <random>
#include <string>

// arff arff

int main(int argc, char **argv) {
  // Check command line arguments
  if (argc != 3) {
    std::cout << "./task1 <n> <block_dim>" << std::endl;
    return 1;
  }

  // Parse inputs
  int n = std::stoi(argv[1]);
  int block_dim = std::stoi(argv[2]);
  if (n < 1 || block_dim < 1 || block_dim > 32) {
    return 1;
  }

  // Get the current time for RNG
  const auto now = std::chrono::high_resolution_clock::now()
                  .time_since_epoch()
                  .count();
  // ---- int: matmul_1 ----
  {
    //RNGesus
    std::mt19937 gen(static_cast<std::mt19937::result_type>(now));
    std::uniform_int_distribution<int> dis1(-10, 10);  // small range keeps n = 2^14 sums far from int overflow

    //allocate mem on device and host
    int *da, *db, *dc, *ha, *hb, *hc;
    cudaMalloc((void**)&da, n * n * sizeof(int));
    cudaMalloc((void**)&db, n * n * sizeof(int));
    cudaMalloc((void**)&dc, n * n * sizeof(int));

    ha = new int[n * n];
    hb = new int[n * n];
    hc = new int[n * n];

    for (int i = 0; i < n * n; ++i) {
        ha[i] = dis1(gen);
        hb[i] = dis1(gen);
    }

    // Copy to device
    cudaMemcpy(da, ha, n * n * sizeof(int), cudaMemcpyHostToDevice);
    cudaMemcpy(db, hb, n * n * sizeof(int), cudaMemcpyHostToDevice);  

    // Timer for kernel
    cudaEvent_t start;
    cudaEvent_t stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    cudaEventRecord(start);

    matmul_1(da, db, dc, n, block_dim);

    cudaDeviceSynchronize();
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    
    // Copy back to host
    cudaMemcpy(hc, dc, n * n * sizeof(int), cudaMemcpyDeviceToHost);

    float milliseconds = 0;
    cudaEventElapsedTime(&milliseconds, start, stop);
    
    // print the first and last elements of C and the time taken
    std::cout << hc[0] << std::endl << hc[n*n - 1] << std::endl << milliseconds << std::endl;


    // Free memory and clean up :3 
    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(da);
    cudaFree(db);
    cudaFree(dc);
    delete[] ha;
    delete[] hb;
    delete[] hc;
  }

  // ---- float: matmul_2 ----
  {
    //RNGesus
    std::mt19937 gen(static_cast<std::mt19937::result_type>(now));
    std::uniform_real_distribution<float> dis1(-1.0f, 1.0f);

    //allocate mem on device and host
    float *da, *db, *dc, *ha, *hb, *hc;
    cudaMalloc((void**)&da, n * n * sizeof(float));
    cudaMalloc((void**)&db, n * n * sizeof(float));
    cudaMalloc((void**)&dc, n * n * sizeof(float));

    ha = new float[n * n];
    hb = new float[n * n];
    hc = new float[n * n];

    for (int i = 0; i < n * n; ++i) {
        ha[i] = dis1(gen);
        hb[i] = dis1(gen);
    }

    // Copy to device
    cudaMemcpy(da, ha, n * n * sizeof(float), cudaMemcpyHostToDevice);
    cudaMemcpy(db, hb, n * n * sizeof(float), cudaMemcpyHostToDevice);  

    // Timer for kernel
    cudaEvent_t start;
    cudaEvent_t stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    cudaEventRecord(start);

    matmul_2(da, db, dc, n, block_dim);

    cudaDeviceSynchronize();
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    
    // Copy back to host
    cudaMemcpy(hc, dc, n * n * sizeof(float), cudaMemcpyDeviceToHost);

    float milliseconds = 0;
    cudaEventElapsedTime(&milliseconds, start, stop);
    
    // print the first and last elements of C and the time taken
    std::cout << hc[0] << std::endl << hc[n*n - 1] << std::endl << milliseconds << std::endl;


    // Free memory and clean up :3 
    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(da);
    cudaFree(db);
    cudaFree(dc);
    delete[] ha;
    delete[] hb;
    delete[] hc;
  }

  // ---- double: matmul_3 ----
  {
    //RNGesus
    std::mt19937 gen(static_cast<std::mt19937::result_type>(now));
    std::uniform_real_distribution<double> dis1(-1.0, 1.0);

    //allocate mem on device and host
    double *da, *db, *dc, *ha, *hb, *hc;
    cudaMalloc((void**)&da, n * n * sizeof(double));
    cudaMalloc((void**)&db, n * n * sizeof(double));
    cudaMalloc((void**)&dc, n * n * sizeof(double));

    ha = new double[n * n];
    hb = new double[n * n];
    hc = new double[n * n];

    for (int i = 0; i < n * n; ++i) {
        ha[i] = dis1(gen);
        hb[i] = dis1(gen);
    }

    // Copy to device
    cudaMemcpy(da, ha, n * n * sizeof(double), cudaMemcpyHostToDevice);
    cudaMemcpy(db, hb, n * n * sizeof(double), cudaMemcpyHostToDevice);  

    // Timer for kernel
    cudaEvent_t start;
    cudaEvent_t stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    cudaEventRecord(start);

    matmul_3(da, db, dc, n, block_dim);

    cudaDeviceSynchronize();
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    
    // Copy back to host
    cudaMemcpy(hc, dc, n * n * sizeof(double), cudaMemcpyDeviceToHost);

    float milliseconds = 0;
    cudaEventElapsedTime(&milliseconds, start, stop);
    
    // print the first and last elements of C and the time taken
    std::cout << hc[0] << std::endl << hc[n*n - 1] << std::endl << milliseconds << std::endl;


    // Free memory and clean up :3 
    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(da);
    cudaFree(db);
    cudaFree(dc);
    delete[] ha;
    delete[] hb;
    delete[] hc;
  }

  return 0;
} 