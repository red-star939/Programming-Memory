/* 호출하는 쪽의 프로그램 */

#include<stdio.h>

#include "myfunc.h"


main()
{
	int num ;
	num = 10 ;
	increment(&num) ;
	
	printf("num=%d", num) ;
}