#include <stdio.h>

// __global__: 이 함수는 GPU(Device)에서 실행되고, CPU(Host)에서 호출됩니다.
__global__ void helloFromGPU() {
    // GPU의 각 스레드가 자신의 ID를 출력합니다.
    printf("Hello from GPU! [Block: %d, Thread: %d]\n", blockIdx.x, threadIdx.x);
}

int main() {
    // 1. CPU에서 먼저 인사합니다.
    printf("Hello from CPU!\n");

    // 2. GPU 커널 실행 (커널 런치)
    // <<<1, 5>>> : 1개의 블록(Block)안에 5개의 스레드(Thread)를 생성하여 실행하라는 뜻입니다.
    helloFromGPU<<<1, 5>>>();

    // 3. 동기화 (중요)
    // CPU는 GPU가 끝날 때까지 기다리지 않고 바로 넘어가기 때문에,
    // 출력을 보기 위해 강제로 기다리게 하는 명령입니다.
    cudaDeviceSynchronize();

    return 0;
}