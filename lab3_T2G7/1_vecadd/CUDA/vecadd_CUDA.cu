#define _POSIX_C_SOURCE 199309L
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <math.h>
#include <cuda_runtime.h>

#define BLOCKSIZE 128

#define CUDA_CHECK(call) \
   do { \
       cudaError_t err = (call); \
       if (err != cudaSuccess) { \
           fprintf(stderr, "CUDA error at %s:%d: %s\n", __FILE__, __LINE__, cudaGetErrorString(err)); \
           return 1; \
       } \
   } while (0)

// TODO
// CUDA vector addition
__global__ void vecadd_cuda(double *A, double *B, double *C, const int N)
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < N)
    {
        C[i] = A[i] + B[i];
    }
}

int main(int argc, char *argv[])
{
    int N;

    if (argc != 2)
    {
        printf("Usage: %s <vector size N>\n", argv[0]);
        return 1;
    }
    else
    {
        N = atoi(argv[1]);
    }
    printf("Vector size: %d\n", N);

    //CUDA events para medir tiempos
    cudaEvent_t start_HD, stop_HD, start_kernel, stop_kernel, start_DH, stop_DH;
    CUDA_CHECK(cudaEventCreate(&start_HD));
    cudaEventCreate(&stop_HD);
    cudaEventCreate(&start_kernel);
    cudaEventCreate(&stop_kernel);
    cudaEventCreate(&start_DH);
    cudaEventCreate(&stop_DH);

    //En el host
    //
    // Memory allocation
    //
    double *A = (double *)malloc(N * sizeof(double));
    double *B = (double *)malloc(N * sizeof(double));
    double *C = (double *)malloc(N * sizeof(double));

    //
    // Initialize vectors
    //
    // TODO
    for (int i = 0; i < N; i++)
    {
        A[i] = (double)i;
        B[i] = (double)(2*(N-i));
    }

    //En el device
    //
    // Memory allocation
    //
    double *d_A, *d_B, *d_C;
    CUDA_CHECK(cudaMalloc((void**)&d_A, N*sizeof(double)));
    CUDA_CHECK(cudaMalloc((void**)&d_B, N*sizeof(double)));
    CUDA_CHECK(cudaMalloc((void**)&d_C, N*sizeof(double)));

    //Copiamos datos del host al device
    CUDA_CHECK(cudaEventRecord(start_HD, 0)); //medimos tiempos
    CUDA_CHECK(cudaMemcpy(d_A, A, N*sizeof(double), cudaMemcpyHostToDevice));
    CUDA_CHECK(cudaMemcpy(d_B, B, N * sizeof(double), cudaMemcpyHostToDevice));

    CUDA_CHECK(cudaMemset(d_C, 0, N * sizeof(double))); //inicializamos el device de C a 0
    CUDA_CHECK(cudaEventRecord(stop_HD, 0)); //medimos tiempos
    CUDA_CHECK(cudaEventSynchronize(stop_HD));

    //grid configuration
    int gridSize = (N + BLOCKSIZE - 1) / BLOCKSIZE;

    //
    // Vector addition
    //
    CUDA_CHECK(cudaEventRecord(start_kernel, 0)); //medimos tiempos
    vecadd_cuda<<<gridSize, BLOCKSIZE>>>(d_A, d_B, d_C, N);
    CUDA_CHECK(cudaDeviceSynchronize());
    CUDA_CHECK(cudaEventRecord(stop_kernel, 0)); //medimos tiempos
    CUDA_CHECK(cudaEventSynchronize(stop_kernel));



    //copiamos el resultado del device al host
    CUDA_CHECK(cudaEventRecord(start_DH, 0)); //medimos tiempos
    CUDA_CHECK(cudaMemcpy(C, d_C, N * sizeof(double), cudaMemcpyDeviceToHost));
    CUDA_CHECK(cudaEventRecord(stop_DH, 0));
    CUDA_CHECK(cudaEventSynchronize(stop_DH));

    //tiempos
    float ms_HD = 0, ms_kernel = 0, ms_DH = 0;
    CUDA_CHECK(cudaEventElapsedTime(&ms_HD, start_HD, stop_HD));
    CUDA_CHECK(cudaEventElapsedTime(&ms_kernel, start_kernel, stop_kernel));
    CUDA_CHECK(cudaEventElapsedTime(&ms_DH, start_DH, stop_DH));

    printf("Copy A and B Host to Device elapsed time: %f ms\n", ms_HD);
    printf("Kernel elapsed time: %f ms\n", ms_kernel);
    printf("Copy C Device to Host elapsed time: %f ms\n", ms_DH);
    printf("Total elapsed time: %f ms\n", ms_HD + ms_kernel + ms_DH);

    //
    // Validation (igual que el modo secuencial)
    //
    // TODO
    // Validate vector addition
    int valid = 1;
    for (int i = 0; i < N; i++) {
        double expected = 2.0 * N - (double)i;
        if (fabs(C[i] - expected) > 1e-6) {
            printf("Validation failed at index %d: C[i]=%.10f, expected=%.10f\n", i, C[i], expected);
            valid = 0;
            break;
        }
    }
    if (valid) {
        printf("Validation passed.\n");
    }

    //
    // Free memory
    //
    //device memory
    cudaFree(d_A);
    cudaFree(d_B);
    cudaFree(d_C);

    //host memory
    free(A);
    free(B);
    free(C);

    //eventos de tiempo
    cudaEventDestroy(start_HD);
    cudaEventDestroy(stop_HD);
    cudaEventDestroy(start_kernel);
    cudaEventDestroy(stop_kernel);
    cudaEventDestroy(start_DH);
    cudaEventDestroy(stop_HD);

    return 0;
}