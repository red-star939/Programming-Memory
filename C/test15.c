#include<stdio.h>

void main()
	{
	int birth, year ;
	printf("Put your birth year ! (XXXX) : ") ;
	scanf("%d", &birth) ;

	year = 2021 - birth + 1 ;
	
	printf("your age is %2d. \n", year) ;
	}
