#include<stdio.h>
#include<string.h>
#include<stdlib.h>

main()
{
	int age ;
	char agestr[20] ;
	char name[30] ;
	char job[30] ;
	char person[200] ;

	puts("your fortune program") ;
	puts("insult your age") ;
	gets(agestr) ;
	age = atoi(agestr) ;

	puts("insult your name") ;
	gets(name) ;

	puts("what is your job?") ;
	gets(job) ;

	sprintf(person, "you, age : %d, name : %s, job : %s right?!", age, name, job) ;
	puts(person) ;
}


