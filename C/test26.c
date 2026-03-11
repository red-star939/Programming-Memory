#include<stdio.h>
#include<string.h>

main()
{
	int length ;
	char str[100] ;

	gets(str) ;
	length = strlen(str) ;

	printf("inputed string length is %d", length) ;
}