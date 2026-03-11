#include<stdio.h>

/*
int func1()
{
	double shinjang[40]; 
	double chejoong[40];
	double shiryuk[40];
	int chungryuk[40];
	int choongchi[40];

	displayStudent(shinjang[1], chejoong[1], shiryuk[1], chungryuk[1], choongchi[1])
	
}

void displayStudent(double shinjang, double chejoong, double shiryuk, int chungryuk, int choongchi){
}
*/


struct Student
{
	double shinjang;
	double chejoong;
	double shiryuk[2];
	int chungryuk[2];
	int choongchi;

};

int main(){
struct Student gildong;
//struct Student *p;
//p=&gildong;

//gildong.shinjang = 153.6;
//p->chejoong = 52.1;

gildong.shinjang = 153.6;
gildong.chejoong = 52.1;
gildong.shiryuk[0] = 1.0;
gildong.shiryuk[1] = 1.2;
gildong.chungryuk[0] = 1;
gildong.chungryuk[1] = 1;
gildong.choongchi = 3;

displayStudent(gildong);

}
