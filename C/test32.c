/* 호출될 때마다 반환이 증가하는 함수 */

int increment()
{
	static int count ;
	count++ ;
	return count ;
}
