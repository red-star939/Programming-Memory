#include "book.h"

#define N (33 * 1024)


// 하나의 긴 GPU 벡터 합
__global__ void add(int *a, int *b, int *c){
	int tid = threadIdx.x + blockIdx.x * blockDim.x;
	while(tid < N){
		c[tid] = a[tid] + b[tid];
		tid += blockDim.x * gridDim.x;
	}
}

int main(void){
	int a[N], b[N], c[N];
	int *dev_a, *dev_b, *dev_c;
	
	// GPU 메모리를 할당한다.
	HANDLE_ERROR(cudaMalloc((void**)&dev_a, N*sizeof(int)));
	HANDLE_ERROR(cudaMalloc((void**)&dev_b, N*sizeof(int)));
	HANDLE_ERROR(cudaMalloc((void**)&dev_c, N*sizeof(int)));

	// CPU로 배열 'a' 와 'b'를 채운다.
	for(int i=0; i<N; i++){
		a[i] = i;
		b[i] = i*i;
	}
	
	// 배열 'a' 와 'b'를 GPU로 복사한다.
	HANDLE_ERROR(cudaMemcpy(dev_a,
						a,
						N*sizeof(int),
						cudaMemcpyHostToDevice));
	HANDLE_ERROR(cudaMemcpy(dev_b,
						b,
						N*sizeof(int),
						cudaMemcpyHostToDevice));

	//add<<<(N+127)/128, 128>>>(dev_a, dev_b, dev_c);
	add<<<128, 128>>>(dev_a, dev_b, dev_c);		// 128개 블록과 블록당 128개 스래드 사용

	// 배열 'c'를 GPU에서 다시 CPU로 복사한다.
	HANDLE_ERROR(cudaMemcpy(c,
						dev_c,
						N*sizeof(int),
						cudaMemcpyDeviceToHost));
	
	// 우리가 요청한 작업을 GPU가 수행했는지 확인한다.
	bool success = true;
	for(int i=0; i<N; i++){
		if((a[i] + b[i]) != c[i]){
			printf("Error: %d + %d != %d\n", a[i], b[i], c[i]);
			success = false;
		}
	}
	if(success) printf("We did it!\n");
 

	// GPU에 할당된 메모리 해제
	cudaFree(dev_a);
	cudaFree(dev_b);
	cudaFree(dev_c);
	
	return 0;
}