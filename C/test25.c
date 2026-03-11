#include<stdio.h>
#include<string.h>

main()
{
	char str[50] ;

	strcpy(str, "string line's ") ;
	strcat(str, "connect ") ;
	strcat(str, "again connect") ;

	puts(str) ;
}
