#include<stdio.h>
#include<stdlib.h>

main()
{
	char str[10] ;
	int num ;
	gets(str) ;
	num = atoi(str) ;

	printf("Do 10 times, it becomes %d", num*10) ;
}
