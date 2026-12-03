#include "reduce.cuh"

__global__ void reduce_kernel(float *g_idata, float *g_odata, unsigned int n){

    // dynamically allocated shared memory
    extern __shared__ float sdata[];
    unsigned int tid = threadIdx.x;
    unsigned int i = blockIdx.x * (blockDim.x * 2) + threadIdx.x;

    // First add during load
    float a = (i < n) ? g_idata[i] : 0.0f;
    float b = (i + blockDim.x < n) ? g_idata[i + blockDim.x] : 0.0f;
    sdata[tid] = a + b;
    __syncthreads();

    for (unsigned int s = blockDim.x / 2; s > 0; s >>= 1) {
        if (tid < s) sdata[tid] += sdata[tid + s];
        __syncthreads();
    }

    // Write result for block to global mem
    if (tid == 0) g_odata[blockIdx.x] = sdata[0];
}

__host__ void reduce(float **input, float **output, unsigned int N,
                     unsigned int threads_per_block){

    // Repeatadly call reduce_kernel until we have a single value left
    while (N > 1) {
        unsigned int blocks = (N + threads_per_block * 2 - 1) / (threads_per_block * 2);
        
        // Launch kernel with dynamically allocated shared memory
        reduce_kernel<<<blocks, threads_per_block, threads_per_block * sizeof(float)>>>(*input, *output, N);
        
        // Swap input and output pointers for next iteration
        float *temp = *input;
        *input = *output;
        *output = temp;
        
        N = blocks;
        
        cudaDeviceSynchronize();
    }

}