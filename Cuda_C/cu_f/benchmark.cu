#include <stdio.h>
#include <cuda_runtime.h>

#define N (1 << 24) // 1600만 개

__global__ void vectorAddGPU(float *a, float *b, float *c, int n) {
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < n) {
        c[i] = a[i] + b[i];
    }
}

void vectorAddCPU(float *a, float *b, float *c, int n) {
    for (int i = 0; i < n; i++) {
        c[i] = a[i] + b[i];
    }
}

int main() {
    printf("[ALFRED] Benchmark v2 (With Warm-up). Data size: %d elements\n", N);

    size_t size = N * sizeof(float);
    float *h_a = (float*)malloc(size);
    float *h_b = (float*)malloc(size);
    float *h_c_cpu = (float*)malloc(size);

    // 데이터 초기화
    for (int i = 0; i < N; i++) {
        h_a[i] = 1.0f; h_b[i] = 2.0f;
    }

    // 1. CPU 측정
    cudaEvent_t start, stop;
    cudaEventCreate(&start); cudaEventCreate(&stop);
    
    printf("Running CPU implementation...\n");
    cudaEventRecord(start);
    vectorAddCPU(h_a, h_b, h_c_cpu, N);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    
    float msCPU = 0;
    cudaEventElapsedTime(&msCPU, start, stop);
    printf(">> CPU Time: %.2f ms\n", msCPU);

    // 2. GPU 준비
    float *d_a, *d_b, *d_c;
    cudaMalloc(&d_a, size);
    cudaMalloc(&d_b, size);
    cudaMalloc(&d_c, size);

    cudaMemcpy(d_a, h_a, size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_b, h_b, size, cudaMemcpyHostToDevice);

    int threadsPerBlock = 256;
    int blocksPerGrid = (N + threadsPerBlock - 1) / threadsPerBlock;

    // [중요] Warm-up: 기록하지 않고 한 번 그냥 돌립니다.
    printf("Warming up GPU...\n");
    vectorAddGPU<<<blocksPerGrid, threadsPerBlock>>>(d_a, d_b, d_c, N);
    cudaDeviceSynchronize(); // 완료 대기

    // 3. GPU 실제 측정
    printf("Running GPU implementation (Real Measure)...\n");
    
    float msGPU = 0;
    cudaEventRecord(start); // 타이머 시작
    vectorAddGPU<<<blocksPerGrid, threadsPerBlock>>>(d_a, d_b, d_c, N); // 두 번째 실행
    cudaEventRecord(stop);  // 타이머 종료
    
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&msGPU, start, stop);

    printf(">> GPU Time: %.2f ms\n", msGPU);

    // -------------------------------------------------------
    printf("-------------------------------------------------------\n");
    printf("Speedup: %.2fx faster\n", msCPU / msGPU);
    printf("-------------------------------------------------------\n");

    cudaFree(d_a); cudaFree(d_b); cudaFree(d_c);
    free(h_a); free(h_b); free(h_c_cpu);
    
    return 0;
}