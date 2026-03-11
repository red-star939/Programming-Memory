#include <iostream>
#include "book.h"

int main(void) {
    cudaDeviceProp prop;
    int count;

    HANDLE_ERROR(cudaGetDeviceCount(&count));
    for(int i = 0; i < count; i++) {
        HANDLE_ERROR(cudaGetDeviceProperties(&prop, i));
        
        // 에러 방지를 위해 속성 조회용 변수 선언
        int clock_rate, timeout_enabled, async_engines;
        HANDLE_ERROR(cudaDeviceGetAttribute(&clock_rate, cudaDevAttrClockRate, i));
        HANDLE_ERROR(cudaDeviceGetAttribute(&timeout_enabled, cudaDevAttrKernelExecTimeout, i));
        HANDLE_ERROR(cudaDeviceGetAttribute(&async_engines, cudaDevAttrAsyncEngineCount, i));

        printf("--- General Information for device %d ---\n", i);
        printf("Name: %s\n", prop.name);
        printf("Compute capability: %d.%d\n", prop.major, prop.minor);
        printf("Clock rate: %d\n", clock_rate); // 직접 참조 대신 변수 사용
        
        printf("Device copy overlap: ");
        if (async_engines > 0) 
            printf("Enabled (Engines: %d)\n", async_engines);
        else 
            printf("Disabled\n");

        printf("Kernel execution timeout: ");
        if (timeout_enabled)
            printf("Enabled\n");
        else
            printf("Disabled\n");

        printf("--- Memory Information for device %d ---\n", i);
        printf("Total global mem: %llu\n", (unsigned long long)prop.totalGlobalMem);
        printf("Total constant mem: %zu\n", prop.totalConstMem);
        printf("Max mem pitch: %zu\n", prop.memPitch);
        printf("Texture Alignment: %zu\n", prop.textureAlignment);

        printf("--- MP Information for device %d ---\n", i);
        printf("Multiprocessor count: %d\n", prop.multiProcessorCount);
        printf("Shared mem per mp: %zu\n", prop.sharedMemPerBlock);
        printf("Registers per mp: %d\n", prop.regsPerBlock);
        printf("Threads in warp: %d\n", prop.warpSize);
        printf("Max threads per block: %d\n", prop.maxThreadsPerBlock);
        printf("Max thread dimensions: (%d, %d, %d)\n",
                prop.maxThreadsDim[0], prop.maxThreadsDim[1],
                prop.maxThreadsDim[2]);
        printf("Max grid dimensions: (%d, %d, %d)\n",
                prop.maxGridSize[0], prop.maxGridSize[1],
                prop.maxGridSize[2]);
        printf("\n");
    }
    return 0;
}