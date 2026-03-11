#include<stdio.h>

void increment(int *p)
{
	(*p)++ ;
}

main()
{
	int num ;
	num = 10 ;
	increment(&num) ;

		printf("num=%d", num) ;
}


