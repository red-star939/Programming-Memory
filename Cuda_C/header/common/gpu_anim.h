/*
 * Copyright 1993-2010 NVIDIA Corporation.  All rights reserved.
 *
 * NVIDIA Corporation and its licensors retain all intellectual property and
 * proprietary rights in and to this software and related documentation.
 * Any use, reproduction, disclosure, or distribution of this software
 * and related documentation without an express license agreement from
 * NVIDIA Corporation is strictly prohibited.
 *
 * Please refer to the applicable NVIDIA end user license agreement (EULA)
 * associated with this source code for terms and conditions that govern
 * your use of this NVIDIA software.
 *
 */


#ifndef __GPU_ANIM_H__
#define __GPU_ANIM_H__

#include <windows.h>
#define GLUT_NO_LIB_PRAGMA
#include <GL/glew.h>    // GLEW를 최상단에 배치하여 수동 선언 대체
#include <GL/glut.h>
#include "cuda.h"
#include "cuda_gl_interop.h"
#include <iostream>


struct GPUAnimBitmap {
    GLuint  bufferObj;
    cudaGraphicsResource *resource;
    int     width, height;
    void    *dataBlock;
    void (*fAnim)(uchar4*,void*,int);
    void (*animExit)(void*);
    void (*clickDrag)(void*,int,int,int,int);
    int     dragStartX, dragStartY;

    GPUAnimBitmap( int w, int h, void *d = NULL ) {
        width = w;
        height = h;
        dataBlock = d;
        clickDrag = NULL;

        // 1. 디바이스 설정: RTX 4050을 직접 지시하여 컨텍스트 충돌 방지
        cudaSetDevice(0); 

        // 2. GLUT 초기화 및 윈도우 생성
        int c = 1;
        char* dummy = "Batcomputer_Render";
        glutInit(&c, &dummy);
        glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGBA);
        glutInitWindowSize(width, height);
        glutCreateWindow("CUDA Animation (RTX 4050 Optimized)");

        // 3. 중요: GLEW 초기화 (윈도우 생성 직후에 수행)
        glewInit();

        // 4. PBO 생성: 수동 포인터 할당 대신 표준 glGenBuffers 사용
        glGenBuffers(1, &bufferObj);
        glBindBuffer(GL_PIXEL_UNPACK_BUFFER_ARB, bufferObj);
        glBufferData(GL_PIXEL_UNPACK_BUFFER_ARB, width * height * 4,
                      NULL, GL_DYNAMIC_DRAW_ARB);

        // 5. CUDA 그래픽스 리소스 등록
        cudaGraphicsGLRegisterBuffer(&resource, bufferObj, cudaGraphicsMapFlagsNone);
    }

    ~GPUAnimBitmap() {
        free_resources();
    }

    void free_resources(void) {
        cudaGraphicsUnregisterResource(resource);
        glBindBuffer(GL_PIXEL_UNPACK_BUFFER_ARB, 0);
        glDeleteBuffers(1, &bufferObj);
    }

    void anim_and_exit(void (*f)(uchar4*,void*,int), void(*e)(void*)) {
        GPUAnimBitmap** bitmap = get_bitmap_ptr();
        *bitmap = this;
        fAnim = f;
        animExit = e;

        glutKeyboardFunc(Key);
        glutDisplayFunc(Draw);
        if (clickDrag != NULL) glutMouseFunc(mouse_func);
        glutIdleFunc(idle_func);
        glutMainLoop();
    }

    static GPUAnimBitmap** get_bitmap_ptr(void) {
        static GPUAnimBitmap* gBitmap;
        return &gBitmap;
    }

    static void idle_func(void) {
        static int ticks = 1;
        GPUAnimBitmap* bitmap = *(get_bitmap_ptr());
        uchar4* devPtr;
        size_t          size;

        cudaGraphicsMapResources(1, &(bitmap->resource), NULL);
        cudaGraphicsResourceGetMappedPointer((void**)&devPtr, &size, bitmap->resource);

        bitmap->fAnim(devPtr, bitmap->dataBlock, ticks++);

        cudaGraphicsUnmapResources(1, &(bitmap->resource), NULL);
        glutPostRedisplay();
    }

    static void Key(unsigned char key, int x, int y) {
        if (key == 27) { // ESC
            GPUAnimBitmap* bitmap = *(get_bitmap_ptr());
            if (bitmap->animExit) bitmap->animExit(bitmap->dataBlock);
            bitmap->free_resources();
            exit(0);
        }
    }

    static void Draw(void) {
        GPUAnimBitmap* bitmap = *(get_bitmap_ptr());
        glClearColor(0.0, 0.0, 0.0, 1.0);
        glClear(GL_COLOR_BUFFER_BIT);
        glDrawPixels(bitmap->width, bitmap->height, GL_RGBA, GL_UNSIGNED_BYTE, 0);
        glutSwapBuffers();
    }

    // 마우스 드래그 콜백 생략 (필요 시 유지 가능)
    static void mouse_func(int button, int state, int mx, int my) {}
};

#endif

