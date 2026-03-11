#include <windows.h>
#define GLUT_NO_LIB_PRAGMA
#include <GL/glew.h>
#include <GL/glut.h>

#include "book.h"
#include "gpu_anim.h"

#define DIM 1024

__global__ void kernel(uchar4 *ptr, int ticks){
	// threadIdx/blockIdx로 픽셀 위치를 결정한다.
	int x = threadIdx.x + blockIdx.x * blockDim.x;
	int y = threadIdx.y + blockIdx.y * blockDim.y;
	int offset = x + y * blockDim.x * gridDim.x;

	// 이제 해당 위치의 값을 계산한다.
	float fx = x - DIM/2;
	float fy = y - DIM/2;
	float d = sqrtf(fx * fx + fy * fy);
	unsigned char grey = (unsigned char)(128.0f + 127.0f * cos(d/10.0f - ticks/7.0f)/(d/10.0f + 1.0f));
	
	// unsigned char*와 대조되는 uchar4에 접근한다.
	ptr[offset].x = grey;
	ptr[offset].y = grey;
	ptr[offset].z = grey;
	ptr[offset].w = 255;
}

void generate_frame(uchar4 *pixels, void* dataBlock, int ticks){
	dim3 grids(DIM/16,DIM/16);
	dim3 threads(16, 16);
	kernel<<<grids,threads>>>(pixels,ticks);
}


int main(void){
	cudaSetDevice(0);
	GPUAnimBitmap bitmap(DIM, DIM, NULL);
	glewInit();
	bitmap.anim_and_exit(
		(void(*)(uchar4*, void*, int))generate_frame, NULL);
	return 0;
}
