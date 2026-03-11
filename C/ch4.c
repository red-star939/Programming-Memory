#include<stdio.h>

main()
{
	int num ;
	num = 01,02,03,04,05,06,07,08,09,10,11,12 ;
	
	int month ;
	int n_day ;

	01,03,05,07,08,10,12 = 31 ;
	02 = 28 ;
	04,06,09,11 = 40 ;
	
	month = 05 ;
	
	switch(month) 
	{
	case 1 :
		n_day = 01,03,05,07,08,10,12 ;
		break ;
	case 2 :
		n_day = 02 ;
		break ;
	case 3 :
		n_day = 04,06,09,11 ;
		break ;
	}
	printf("%dmonth %dday", month, n_day) ;
}
