#include "cuda.h"
#include "book.h"
#include "cpu_anim.h"

#define DIM 1024
#define PI 3.1415926535897932f
#define MAX_TEMP 1.0f
#define MIN_TEMP 0.0001f
#define SPEED 0.25f

//GPU쪽에 존재한다.
texture<float> texConstSrc;
texture<float> texIn;
texture<float> texOut;

HANDLE_ERROR(cudaMalloc((void**)&data.dev_inSrc,
					imageSize));
HANDLE_ERROR(cudaMalloc((void**)&data.dev_outSrc,
					imageSize));
HANDLE_ERROR(cudaMalloc((void**)&data.dev_constSrc,
					imageSize));

HANDLE_ERROR(cudaBindTexture(NULL, texConstSrc,
					data.dev_constSrc,
					imageSize));
HANDLE_ERROR(cudaBindTexture(NULL, texIn,
					data.dev_inSrc,
					imageSize));
HANDLE_ERROR(cudaBindTexture(NULL, texOut,
					data.dev_outSrc,
					imageSize));

__global__ void blend_kernel(float *dst, bool dstOut){
	// threadIdx/blockIdx로 픽셀 위치를 결정한다.
	int x = threadIdx.x + blockIdx.x * blockDim.x;
	int y = threadIdx.y + blockIdx.y * blockDim.y;
	int offset = x + y * blockDim.x * gridDim.x;
	
	int left = offset - 1;
	int right = offset + 1;
	if(x==0) left++;
	if(x==DIM-1) right--;

	int top = offset - DIM;
	int bottom = offset + DIM;
	if(y==0) top += DIM;
	if(y==DIM-1) bottom -= DIM;
	
	float t, l, c, r, b;
	if(dstOut){
		t = tex1Dfetch(texIn,top);
		l = tex1Dfetch(texIn,left);
		c = tex1Dfetch(texIn,offset);
		r = tex1Dfetch(texIn,right);
		b = tex1Dfetch(texIn,bottom);
	}
	else{
		t = tex1Dfetch(texOut,top);
		l = tex1Dfetch(texOut,left);
		c = tex1Dfetch(texOut,offset);
		r = tex1Dfetch(texOut,right);
		b = tex1Dfetch(texOut,bottom);
	}
	dst[offset] = c + SPEED * (t + b + r + l - 4 * c);
}

__global__ void copy_const_kernel(float *iptr){
	// threadIdx/blockIdx로 픽셀 위치를 결정한다.
	int x = threadIdx.x + blockIdx.x * blockDim.x;
	int y = threadIdx.y + blockIdx.y * blockDim.y;
	int offset = x + y * blockDim.x * gridDim.x;

	float c = tex1Dfetch(texConstSrc, offset);
	if(c != 0)
		iptr[offset] = c;
}

void anim_gpu(DataBlock *d, int ticks){
	HANDLE_ERROR(cudaEventRecord(d->start, 0));
	dim3 blocks(DIM/16, DIM/16);
	dim3 threads(16,16);
	CPUAnimBitmap * bitmap = d->bitmap;

	// 텍스처가 전역으로 선언되고 바인되었으므로, 루프가 반복될 때마다 플래그를 이용하여 입력과 출력을 결정한다.
	volatile bool dstOut = true;
	for(int i = 0; i<90; i++){
		float *in, *out;
		if(dstOut){
			in = d->dev_inSrc;
			out = d->dev_outSrc;
		}
		else{
			out = d->dev_inSrc;
			in = d->dev_outSrc;
		}
		copy_const_kernel<<<blocks, threads>>>(in);
		blend_kernel<<<blocks, threads>>>(out, dstOut);
		dstOut = !dstOut;
	}
	float_to_color<<<blocks, threads>>>(d->output_bitmap,
							d->dev_inSrc);
	
	HANDLE_ERROR(cudaMemcpy(bitmap->get_ptr(),
						d->output_bitmap,
						bitmap->image_size(),
						cudaMemcpyDeviceToHost));

	HANDLE_ERROR(cudaEventRecord(d->stop, 0));
	HANDLE_ERROR(cudaEventSynchronize(d->stop));
	float elapsedTime;

	HANDLE_ERROR(cudaEventElapsedTime(&elapsedTime,
								d->start, d->stop));
	d->totalTime += elapsedTime;
	++d->frames;
	printf("Average Time per frame: %3.1f ms\n",
		d->totalTime/d->frames);
}


void anim_exit(DataBlock *d){
	cudaUnbindTexture(texIn);
	cudaUnbindTexture(texOut);
	cudaUnbindTexture(texConstSrc);
	cudaFree(d->dev_inSrc);
	cudaFree(d->dev_outSrc);
	cudaFree(d->dev_constSrc);

	HANDLE_ERROR(cudaEventDestroy(d->start));
	HANDLE_ERROR(cudaEventDestroy(d->stop));	
}