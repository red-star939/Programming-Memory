#include "book.h"

#define SIZE (100*1024*1024)

__global__ void histo_kernel(unsigned char *buffer,
					long size,
					unsigned int *histo){

	__shared__ unsigned int temp[256];
	temp[threadIdx.x] = 0;
	__syncthreads();

	int i = threadIdx.x + blockIdx.x * blockDim.x;
	int stride = blockDim.x * gridDim.x;
	while(i<size){
		atomicAdd(&(histo[buffer[i]]), 1);
		i += stride;
	}
	__syncthreads();
	atomicAdd(&(histo[threadIdx.x]), temp[threadIdx.x]);
}

int main(void){
	unsigned char *buffer = (unsigned char*)big_random_block(SIZE);
	cudaEvent_t start, stop;
	HANDLE_ERROR(cudaEventCreate(&start));
	HANDLE_ERROR(cudaEventCreate(&stop));

	// 수집한 데이터를 위해 GPU 메모리를 할당한다.
	unsigned char *dev_buffer;
	unsigned int *dev_histo;
	HANDLE_ERROR(cudaMalloc((void**)&dev_buffer, SIZE));
	HANDLE_ERROR(cudaMemcpy(dev_buffer, buffer, SIZE, cudaMemcpyHostToDevice));
	HANDLE_ERROR(cudaMalloc((void**)&dev_histo,
						256 * sizeof(long)));
	HANDLE_ERROR(cudaMemset(dev_histo, 0,
						256 * sizeof(int)));
	
	HANDLE_ERROR(cudaEventRecord(start, 0));


	// 커널 실행 구성 설정 및 호출
	int threads = 256;
	int blocks = 48;
	histo_kernel<<<blocks, threads>>>(dev_buffer, SIZE, dev_histo);
	
	HANDLE_ERROR(cudaEventRecord(stop, 0));
	HANDLE_ERROR(cudaEventSynchronize(stop));

	unsigned int histo[256];
	HANDLE_ERROR(cudaMemcpy(histo, dev_histo,
						256 * sizeof(int),
						cudaMemcpyDeviceToHost));

	float elapsedTime;
	HANDLE_ERROR(cudaEventElapsedTime(&elapsedTime,
								start, stop));
	printf("Time to generate: %3.1f ms\n", elapsedTime);

	long histoCount = 0;
	for(int i=0; i<256; i++){
		histoCount += histo[i];
	}
	printf("Histogram Sum: %ld (Expected: %d)\n", histoCount, SIZE);
	
	// CPU를 이용하여 동일한 횟수인지를 확인한다.
	for (int i=0; i<SIZE; i++)
		histo[buffer[i]]--;
	for (int i=0; i<256; i++){
		if(histo[i] != 0)
			printf("Failure at %d!\n", i);
	}
	
	HANDLE_ERROR(cudaEventDestroy(start));
	HANDLE_ERROR(cudaEventDestroy(stop));
	cudaFree(dev_histo);
	cudaFree(dev_buffer);
	free(buffer);
	return 0;

}