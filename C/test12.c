#include<stdio.h>

main()
{
	int days[12] =
	{
		31, 28, 31, 30, 31, 30,
		31, 31, 30, 31, 30, 31
	};
	int i ;

	for(i=1; i<=12; i++)
	{
		printf("%dmonth has %ddays.\n", i, days[i-1]) ;
	}
}
