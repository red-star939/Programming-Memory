#include<stdio.h>

int main(void) {
	int a, b, c, d, e, f, g;
	scanf("%d %d", &a, &b);
	c = a + b;
	d = a - b;
	e = a*b;
	f = a/b;
	g = a%b;

	printf("a + b = %d\na - b = %d\na x b = %d\nquotient = %d\nremainder = %d", c, d, e, f, g);
	return 0;
}
