#include<stdio.h>
#include<string.h>

main()
{
	char str[10] ;

	strncpy(str, "I am very very long long string.", 9) ;

	str[9] = '\0' ;
	puts(str) ;
}

