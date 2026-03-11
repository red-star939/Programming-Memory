#include<stdio.h>

void increment(int *p) ; 	/* 이것이 프로토타입 선언 */

main()
{
	int num ;

	num = 10 ;
	increment(&num) ;

	printf("num=%d", num) ;
}

void increment(int *p)
{
	(*p)++ ;
}

