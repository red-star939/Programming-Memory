#include<stdio.h>

main()
{
	int a ;
	int *p ;

	a = 10 ;

	p =&a ;
	*p -= 3 ;
	printf("*p=%d\n", *p) ;
	printf("a=%d\n", a) ;
}
