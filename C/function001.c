#include<stdio.h>
#include<stdlib.h>

int larger(int a, int b)
{
	int result ;
	if(a>b)
	{
		return a ;
	}
	else
	{
		return b ;
	}
}

main()
{
	char str1[100] ;
	char str2[100] ;
	int num1 ;
	int num2 ;
	int result ;

	gets(str1) ;
	gets(str2) ;

	num1 = atoi(str1);
	num2 = atoi(str2);

	result = larger(num1, num2) ;

	printf("larger num is %d", result);
}
