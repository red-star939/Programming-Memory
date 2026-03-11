#include<stdio.h>

main()
{
	int days[12] =
	{
		31, 28, 31, 30, 31, 30,
		31, 31, 30, 31, 30, 31
	} ;
	int month, n_day ;
	
	month = 2 ;

	n_day = days[month-1] ;
	
	printf("%dmonth has %ddays.", month, n_day) ;
}
