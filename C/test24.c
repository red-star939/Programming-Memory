#include<stdio.h>
#include<string.h>

main()
{
	char pass[30] ;

	gets(pass) ;
	if(strcmp(pass, "secret")==0)
	{
		puts("correct") ;
	}
	else
	{
		puts("incorrect") ;
	}
}
