#include<stdio.h>

main()
{
	int result ;

	result = 100 ;
	
	switch(result)
	{
	case  100 :
		puts("Your test score is perfect. great job.") ;
		break ;
	case 80 :
		puts("Your test score is good. well done.") ;
		break ;
	case 60 :
		puts("Your test score is so so. try harder.") ;
		break ;
	case 40 :
		puts("Yout test score is failure. try next year.") ;
		break ;
	case 10 :
		puts("Passfail. are you really finish this course completion?") ;
		break ;
	}
}
		