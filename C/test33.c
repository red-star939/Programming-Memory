/* 호출될 때마다 반화값이 증감하는 함수 */

static int count ;

int increment()
{
	count++ ;
	return count ;
}

int decrement()
{
	count-- ;
	return count ;
}
