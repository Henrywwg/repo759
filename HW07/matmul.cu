#include "matmul.cuh"

__global__ void matmul_kernel(const int *A, const int *B, int *C, unsigned int n,
                              unsigned int block_dim){

    // We're a singlel tile :3
    int row = blockIdx.y * block_dim + threadIdx.y;
    int col = blockIdx.x * block_dim + threadIdx.x;

    // Dynamic shared memory, split into three regions:
    // 1. tile_a: block_dim * block_dim elements for matrix A
    // 2. tile_b: block_dim * block_dim elements for matrix B
    // 3. shared_out: block_dim * block_dim elements for the output matrix C;
    extern __shared__ int shared_mem[];
    int *tile_a = shared_mem;
    int *tile_b = tile_a + (block_dim * block_dim);
    int sum = 0;

    // Stride through matrices in bd increments
    for (unsigned int i = 0; i < n; i += block_dim) {
        // Load tile from matrix A into shared memory
        if ((threadIdx.x + i < n) && (row < n)) {
            tile_a[threadIdx.y * block_dim + threadIdx.x] = A[row * n + i + threadIdx.x];
        } else {
            tile_a[threadIdx.y * block_dim + threadIdx.x] = 0;
        }

        // Load tile from matrix B into shared memory
        if ((col < n) && (threadIdx.y + i < n)) {
            tile_b[threadIdx.y * block_dim + threadIdx.x] = B[(i + threadIdx.y) * n + col];
        } else {
            tile_b[threadIdx.y * block_dim + threadIdx.x] = 0;
        }
        __syncthreads();

        for (unsigned int j = 0; j < block_dim; j++) {
            sum += tile_a[threadIdx.y * block_dim + j] * tile_b[j * block_dim + threadIdx.x];
        }

        // Kitchen sink
        __syncthreads();

    }

    // If output pixel is in bounds, write its value to global memory
    if ((row < n) && (col < n)) {
        C[row * n + col] = sum;
    }

}

__global__ void matmul_kernel(const float *A, const float *B, float *C, unsigned int n,
                              unsigned int block_dim){

    // We're a singlel tile :3
    int row = blockIdx.y * block_dim + threadIdx.y;
    int col = blockIdx.x * block_dim + threadIdx.x;

    // Dynamic shared memory, split into three regions:
    // 1. tile_a: block_dim * block_dim elements for matrix A
    // 2. tile_b: block_dim * block_dim elements for matrix B
    // 3. shared_out: block_dim * block_dim elements for the output matrix C;
    // Distinct name per type: extern __shared__ arrays with the same name but
    // different types cannot be declared in the same file
    extern __shared__ float shared_mem_float[];
    float *tile_a = shared_mem_float;
    float *tile_b = tile_a + (block_dim * block_dim);
    float sum = 0;

    // Stride through matrices in bd increments
    for (unsigned int i = 0; i < n; i += block_dim) {
        // Load tile from matrix A into shared memory
        if ((threadIdx.x + i < n) && (row < n)) {
            tile_a[threadIdx.y * block_dim + threadIdx.x] = A[row * n + i + threadIdx.x];
        } else {
            tile_a[threadIdx.y * block_dim + threadIdx.x] = 0;
        }

        // Load tile from matrix B into shared memory
        if ((col < n) && (threadIdx.y + i < n)) {
            tile_b[threadIdx.y * block_dim + threadIdx.x] = B[(i + threadIdx.y) * n + col];
        } else {
            tile_b[threadIdx.y * block_dim + threadIdx.x] = 0;
        }
        __syncthreads();

        for (unsigned int j = 0; j < block_dim; j++) {
            sum += tile_a[threadIdx.y * block_dim + j] * tile_b[j * block_dim + threadIdx.x];
        }

        // Kitchen sink
        __syncthreads();

    }

    // If output pixel is in bounds, write its value to global memory
    if ((row < n) && (col < n)) {
        C[row * n + col] = sum;
    }

}

__global__ void matmul_kernel(const double *A, const double *B, double *C, unsigned int n,
                              unsigned int block_dim){

    // We're a singlel tile :3
    int row = blockIdx.y * block_dim + threadIdx.y;
    int col = blockIdx.x * block_dim + threadIdx.x;

    // Dynamic shared memory, split into three regions:
    // 1. tile_a: block_dim * block_dim elements for matrix A
    // 2. tile_b: block_dim * block_dim elements for matrix B
    // 3. shared_out: block_dim * block_dim elements for the output matrix C;
    // Distinct name per type: extern __shared__ arrays with the same name but
    // different types cannot be declared in the same file
    extern __shared__ double shared_mem_double[];
    double *tile_a = shared_mem_double;
    double *tile_b = tile_a + (block_dim * block_dim);
    double sum = 0;

    // Stride through matrices in bd increments
    for (unsigned int i = 0; i < n; i += block_dim) {
        // Load tile from matrix A into shared memory
        if ((threadIdx.x + i < n) && (row < n)) {
            tile_a[threadIdx.y * block_dim + threadIdx.x] = A[row * n + i + threadIdx.x];
        } else {
            tile_a[threadIdx.y * block_dim + threadIdx.x] = 0;
        }

        // Load tile from matrix B into shared memory
        if ((col < n) && (threadIdx.y + i < n)) {
            tile_b[threadIdx.y * block_dim + threadIdx.x] = B[(i + threadIdx.y) * n + col];
        } else {
            tile_b[threadIdx.y * block_dim + threadIdx.x] = 0;
        }
        __syncthreads();

        for (unsigned int j = 0; j < block_dim; j++) {
            sum += tile_a[threadIdx.y * block_dim + j] * tile_b[j * block_dim + threadIdx.x];
        }

        // Kitchen sink
        __syncthreads();

    }

    // If output pixel is in bounds, write its value to global memory
    if ((row < n) && (col < n)) {
        C[row * n + col] = sum;
    }

}

__host__ void matmul_1(const int *A, const int *B, int *C, unsigned int n,
                       unsigned int block_dim){
    
    // Launch the kernel
    dim3 grid_dim((n + block_dim - 1) / block_dim, (n + block_dim - 1) / block_dim);
    dim3 block_dim3(block_dim, block_dim);

    size_t shared_bytes = 2 * block_dim * block_dim * sizeof(int);
    matmul_kernel<<<grid_dim, block_dim3, shared_bytes>>>(A, B, C, n, block_dim);
    
    // Syncthreads
    cudaDeviceSynchronize();


    
}

__host__ void matmul_2(const float *A, const float *B, float *C, unsigned int n,
                       unsigned int block_dim){
    
    // Launch the kernel
    dim3 grid_dim((n + block_dim - 1) / block_dim, (n + block_dim - 1) / block_dim);
    dim3 block_dim3(block_dim, block_dim);

    size_t shared_bytes = 2 * block_dim * block_dim * sizeof(float);
    matmul_kernel<<<grid_dim, block_dim3, shared_bytes>>>(A, B, C, n, block_dim);
    
    // Syncthreads
    cudaDeviceSynchronize();


    
}

__host__ void matmul_3(const double *A, const double *B, double *C, unsigned int n,
                       unsigned int block_dim){
    
    // Launch the kernel
    dim3 grid_dim((n + block_dim - 1) / block_dim, (n + block_dim - 1) / block_dim);
    dim3 block_dim3(block_dim, block_dim);

    size_t shared_bytes = 2 * block_dim * block_dim * sizeof(double);
    matmul_kernel<<<grid_dim, block_dim3, shared_bytes>>>(A, B, C, n, block_dim);
    
    // Syncthreads
    cudaDeviceSynchronize();


    
}