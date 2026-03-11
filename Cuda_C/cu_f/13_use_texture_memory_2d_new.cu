#include "cuda.h"
#include "book.h"
#include "cpu_anim.h"

#define DIM 1024
#define PI 3.1415926535897932f
#define MAX_TEMP 1.0f
#define MIN_TEMP 0.0001f
#define SPEED 0.25f

struct DataBlock {
    unsigned char *output_bitmap;
    float *dev_inSrc;
    float *dev_outSrc;
    float *dev_constSrc;
    cudaTextureObject_t texIn, texOut, texConst; // 텍스처 객체 추가
    CPUAnimBitmap *bitmap;
    cudaEvent_t start, stop;
    float totalTime;
    float frames;
};

// 커널: 텍스처 객체를 인자로 전달받음
__global__ void blend_kernel(float *dst, cudaTextureObject_t tIn, cudaTextureObject_t tOut, bool dstOut) {
    int x = threadIdx.x + blockIdx.x * blockDim.x;
    int y = threadIdx.y + blockIdx.y * blockDim.y;
    int offset = x + y * blockDim.x * gridDim.x;

    if (x >= DIM || y >= DIM) return;

    float t, l, c, r, b;
    cudaTextureObject_t tex = dstOut ? tIn : tOut;

    // tex2D 호출 시 첫 번째 인자로 객체 핸들을 전달
    t = tex2D<float>(tex, (float)x, (float)(y - 1));
    l = tex2D<float>(tex, (float)(x - 1), (float)y);
    c = tex2D<float>(tex, (float)x, (float)y);
    r = tex2D<float>(tex, (float)(x + 1), (float)y);
    b = tex2D<float>(tex, (float)x, (float)(y + 1));

    dst[offset] = c + SPEED * (t + b + r + l - 4 * c);
}

__global__ void copy_const_kernel(float *iptr, cudaTextureObject_t texConst) {
    int x = threadIdx.x + blockIdx.x * blockDim.x;
    int y = threadIdx.y + blockIdx.y * blockDim.y;
    int offset = x + y * blockDim.x * gridDim.x;

    float c = tex2D<float>(texConst, (float)x, (float)y);
    if (c != 0) iptr[offset] = c;
}

// 텍스처 객체 생성 도우미 함수
void create_tex_obj(cudaTextureObject_t *obj, float *devPtr) {
    cudaResourceDesc resDesc;
    memset(&resDesc, 0, sizeof(resDesc));
    resDesc.resType = cudaResourceTypePitch2D;
    resDesc.res.pitch2D.devPtr = devPtr;
    resDesc.res.pitch2D.width = DIM;
    resDesc.res.pitch2D.height = DIM;
    resDesc.res.pitch2D.pitchInBytes = DIM * sizeof(float);
    resDesc.res.pitch2D.desc = cudaCreateChannelDesc<float>();

    cudaTextureDesc texDesc;
    memset(&texDesc, 0, sizeof(texDesc));
    texDesc.readMode = cudaReadModeElementType;
    texDesc.addressMode[0] = cudaAddressModeClamp;
    texDesc.addressMode[1] = cudaAddressModeClamp;
    texDesc.filterMode = cudaFilterModePoint;

    HANDLE_ERROR(cudaCreateTextureObject(obj, &resDesc, &texDesc, NULL));
}

void anim_gpu(DataBlock *d, int ticks) {
    HANDLE_ERROR(cudaEventRecord(d->start, 0));
    dim3 blocks(DIM / 16, DIM / 16);
    dim3 threads(16, 16);

    volatile bool dstOut = true;
    for (int i = 0; i < 90; i++) {
        float *in, *out;
        if (dstOut) { in = d->dev_inSrc; out = d->dev_outSrc; }
        else { out = d->dev_inSrc; in = d->dev_outSrc; }

        copy_const_kernel<<<blocks, threads>>>(in, d->texConst);
        blend_kernel<<<blocks, threads>>>(out, d->texIn, d->texOut, dstOut);
        dstOut = !dstOut;
    }

    float_to_color<<<blocks, threads>>>(d->output_bitmap, d->dev_inSrc);
    HANDLE_ERROR(cudaMemcpy(d->bitmap->get_ptr(), d->output_bitmap, d->bitmap->image_size(), cudaMemcpyDeviceToHost));
    HANDLE_ERROR(cudaEventRecord(d->stop, 0));
    HANDLE_ERROR(cudaEventSynchronize(d->stop));
    
    float elapsedTime;
    HANDLE_ERROR(cudaEventElapsedTime(&elapsedTime, d->start, d->stop));
    d->totalTime += elapsedTime;
    d->frames++;
    printf("Average Time per frame: %3.1f ms\n", d->totalTime / d->frames);
}

void anim_exit(DataBlock *d) {
    cudaDestroyTextureObject(d->texIn);
    cudaDestroyTextureObject(d->texOut);
    cudaDestroyTextureObject(d->texConst);
    cudaFree(d->dev_inSrc);
    cudaFree(d->dev_outSrc);
    cudaFree(d->dev_constSrc);
    HANDLE_ERROR(cudaEventDestroy(d->start));
    HANDLE_ERROR(cudaEventDestroy(d->stop));
}

int main(void) {
    DataBlock data;
    CPUAnimBitmap bitmap(DIM, DIM, &data);
    data.bitmap = &bitmap;
    data.totalTime = 0; data.frames = 0;
    
    HANDLE_ERROR(cudaEventCreate(&data.start));
    HANDLE_ERROR(cudaEventCreate(&data.stop));

    int imageSize = bitmap.image_size();
    HANDLE_ERROR(cudaMalloc((void**)&data.output_bitmap, imageSize));
    HANDLE_ERROR(cudaMalloc((void**)&data.dev_inSrc, imageSize));
    HANDLE_ERROR(cudaMalloc((void**)&data.dev_outSrc, imageSize));
    HANDLE_ERROR(cudaMalloc((void**)&data.dev_constSrc, imageSize));

    // 텍스처 객체 생성
    create_tex_obj(&data.texIn, data.dev_inSrc);
    create_tex_obj(&data.texOut, data.dev_outSrc);
    create_tex_obj(&data.texConst, data.dev_constSrc);

    // [데이터 초기화 로직 - 기존과 동일하므로 중략]
    float *temp = (float*)malloc(imageSize);
    for(int i=0; i<DIM*DIM; i++) {
        temp[i] = 0;
        int x = i%DIM; int y = i/DIM;
        if((x>300)&&(x<600)&&(y>310)&&(y<601)) temp[i] = MAX_TEMP;
    }
    HANDLE_ERROR(cudaMemcpy(data.dev_constSrc, temp, imageSize, cudaMemcpyHostToDevice));
    
    for(int y=800; y<DIM; y++) for(int x=0; x<200; x++) temp[x+y*DIM] = MAX_TEMP;
    HANDLE_ERROR(cudaMemcpy(data.dev_inSrc, temp, imageSize, cudaMemcpyHostToDevice));
    free(temp);

    bitmap.anim_and_exit((void(*)(void*, int))anim_gpu, (void(*)(void*))anim_exit);
}