#include<stdio.h>

struct Student{
	int grade;
	double score;
	char name[20];
};

int main(){
	struct Student student[5];
	int i = 0;
	for(i=0; i<5; i++){
	printf("input grade, score, name: ");
	scanf("%d %lf", &student[i].grade, &student[i].score);
	gets(student[i].name);
	}
	for(i=0;i<5;i++){
printf("%d %lf %s\n", student[i].grade, student[i].score, student[i].name);
	}

}