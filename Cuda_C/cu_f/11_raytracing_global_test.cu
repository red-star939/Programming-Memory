#include "cuda.h"
#include "book.h"
#include "cpu_bitmap.h"

#define rnd(x) (x*rand()/RAND_MAX)
#define SPHERES 20
#define INF 2e10f
#define DIM 1024

struct Sphere {
    float r,g,b;
    float radius;
    float x,y,z;
    __device__ float hit(float ox, float oy, float *n){
        float dx = ox - x;
        float dy = oy - y;
        if(dx*dx+dy*dy < radius*radius){
            float dz = sqrtf(radius*radius - dx*dx - dy*dy);
            *n = dz/sqrtf(radius*radius);
            return dz + z;
        }
        return -INF;
    }
};

// [차이점] __constant__를 사용하지 않고 매개변수로 s를 전달받음
__global__ void kernel(unsigned char *ptr, Sphere *s){
    int x = threadIdx.x + blockIdx.x * blockDim.x;
    int y = threadIdx.y + blockIdx.y * blockDim.y;
    int offset = x + y * blockDim.x * gridDim.x;
    float ox = (x - DIM/2);
    float oy = (y - DIM/2);

    float r=0, g=0, b=0;
    float maxz = -INF;
    for(int i = 0; i<SPHERES; i++){
        float n;
        float t = s[i].hit(ox, oy, &n);
        if(t > maxz){
            float fscale = n;
            r = s[i].r * fscale;
            g = s[i].g * fscale;
            b = s[i].b * fscale;
            maxz = t; // [수정] maxz 업데이트 추가
        }
    }

    ptr[offset*4 + 0] = (int)(r * 255);
    ptr[offset*4 + 1] = (int)(g * 255);
    ptr[offset*4 + 2] = (int)(b * 255);
    ptr[offset*4 + 3] = 255;
}

int main(void){
    cudaEvent_t start, stop;
    HANDLE_ERROR(cudaEventCreate(&start));
    HANDLE_ERROR(cudaEventCreate(&stop));
    HANDLE_ERROR(cudaEventRecord(start, 0));

    CPUBitmap bitmap(DIM, DIM);
    unsigned char *dev_bitmap;
    Sphere *dev_s; // 전역 메모리용 포인터

    HANDLE_ERROR(cudaMalloc((void**)&dev_bitmap, bitmap.image_size()));
    // [차이점] cudaMalloc으로 전역 메모리 공간 확보
    HANDLE_ERROR(cudaMalloc((void**)&dev_s, sizeof(Sphere) * SPHERES));

    Sphere* temp_s = (Sphere*)malloc(sizeof(Sphere) * SPHERES);
    for (int i=0; i<SPHERES; i++){
        temp_s[i].r = rnd(1.0f); temp_s[i].g = rnd(1.0f); temp_s[i].b = rnd(1.0f);
        temp_s[i].x = rnd(1000.0f) - 500; temp_s[i].y = rnd(1000.0f) - 500;
        temp_s[i].z = rnd(1000.0f) - 500; temp_s[i].radius = rnd(100.0f) + 20;
    }

    // [차이점] cudaMemcpy를 사용하여 전역 메모리로 복사
    HANDLE_ERROR(cudaMemcpy(dev_s, temp_s, sizeof(Sphere) * SPHERES, cudaMemcpyHostToDevice));
    free(temp_s);

    dim3 grids(DIM/16, DIM/16);
    dim3 threads(16,16);
    // [차이점] 커널 인자로 dev_s를 전달
    kernel<<<grids, threads>>>(dev_bitmap, dev_s);

    HANDLE_ERROR(cudaMemcpy(bitmap.get_ptr(), dev_bitmap, bitmap.image_size(), cudaMemcpyDeviceToHost));

    HANDLE_ERROR(cudaEventRecord(stop, 0));
    HANDLE_ERROR(cudaEventSynchronize(stop));
    float elapsedTime;
    HANDLE_ERROR(cudaEventElapsedTime(&elapsedTime, start, stop));
    
    printf("Global Memory Time: %3.1f ms\n", elapsedTime);

    bitmap.display_and_exit();
    
    cudaFree(dev_bitmap);
    cudaFree(dev_s); // [차이점] 직접 해제 필요
    return 0;
}