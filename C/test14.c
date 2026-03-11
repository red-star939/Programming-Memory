#include<stdio.h>
#define END '*'

void main()
	{
	char munja ;
	munja = getchar() ;
	
	while(munja != END)
	{
	putchar(munja) ;
	munja = getchar() ;
	}
}
