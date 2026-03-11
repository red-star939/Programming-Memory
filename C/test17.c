#include<stdio.h>

main()
{
	int a[5] = {1, 2, 3, 4, 5} ; 
	int *p ;
	int i ;

	p = a ;

	for(i=0; i<5; i++)
	{
		printf("%d\n", *(p+i)) ;
	}
}
