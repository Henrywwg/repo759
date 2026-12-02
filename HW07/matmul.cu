#include "matmul.h"

__global__ void matmul_kernel(const int *A, const int *B, int *C, unsigned int n,
                              unsigned int block_dim){

    // Dynamic shared memory, split into three regions:
    // 1. tile_a: block_dim * block_dim elements for matrix A
    // 2. tile_b: block_dim * block_dim elements for matrix B
    // 3. shared_out: block_dim * block_dim elements for the output matrix C;
    extern __shared__ int shared_mem[];
    int *tile_a = shared_mem;
    int *tile_b = tile_a + (block_dim * block_dim);

    // Fill shared mem
    for (unsigned int i = threadIdx.x; i < block_dim * block_dim; i += blockDim.x) {
        unsigned int row = i / block_dim;
        unsigned int col = i % block_dim;

        unsigned int global_row = blockIdx.y * block_dim + row;
        unsigned int global_col = blockIdx.x * block_dim + col;

        if (global_row < n && global_col < n) {
            tile_a[row * block_dim + col] = A[global_row * n + global_col];
            tile_b[row * block_dim + col] = B[global_row * n + global_col];
        } else {
            tile_a[row * block_dim + col] = 0;
            tile_b[row * block_dim + col] = 0;
        }
    }

    unsigned int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx >= n * n) return;

    unsigned int row = idx / n;
    unsigned int col = idx % n;

    int sum = 0;
    for (unsigned int k = 0; k < n; ++k) {
        sum += tile_a[row * block_dim + k] * tile_b[k * block_dim + col];
    }
    
    // Syncthreads
    cudaDeviceSynchronize();

    // Copy back to main mem
    if (row < n && col < n) {
        C[row * n + col] = sum;
    }


}

__global__ void matmul_kernel(const float *A, const float *B, float *C, unsigned int n,
                              unsigned int block_dim){



}

__global__ void matmul_kernel(const double *A, const double *B, double *C, unsigned int n,
                              unsigned int block_dim){



}

__host__ void matmul_1(const int *A, const int *B, int *C, unsigned int n,
                       unsigned int block_dim){

}

__host__ void matmul_2(const float *A, const float *B, float *C, unsigned int n,
                       unsigned int block_dim){


}

__host__ void matmul_3(const double *A, const double *B, double *C,
                       unsigned int n, unsigned int block_dim){


}