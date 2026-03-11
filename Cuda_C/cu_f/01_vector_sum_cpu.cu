#include "book.h"

#define N 10

void add(int *a, int *b, int *c){
	int tid = 0;	// 0번째 cpu
	while(tid < N){
		c[tid] = a[tid] + b[tid];
		tid += 1;	//하나의 cpu를 가지고 있으므로 하나씩 증가
	}
}

int main(void){
	int a[N], b[N], c[N];
	
	for (int i=0; i<N; i++){
		a[i] = -i;
		b[i] = i * i;
	}

	add (a, b, c);
	
	for(int i=0; i<N; i++){
		printf("%d + %d = %d\n", a[i], b[i], c[i]);
	}

	return 0;
}