#include <stdio.h>
#include <stdlib.h>
#define MaxString 1000

/* This is P1 version 3. Now we have the struct.*/

struct pnode{
    struct pnode *next; /*next pointer for the hash bucket*/
    struct pnode *back; /*position from which this one came*/
    int cost;           /*# of moves it took to get here*/
    char piece;         /*piece that moved to this position*/
    char dir;           /*direction moved to enter this position*/
    char board[2][6];   /*this position's board*/
    };

struct pnode* newPos(){
    struct pnode* somePos = (struct pnode*) malloc(sizeof(struct pnode));
       if(somePos == NULL){
           printf ("Malloc Failed");
           exit(1);
    }
    somePos->next = NULL;
    somePos->back = NULL;
    somePos->cost = 0;
    return somePos;
}

struct typeQueue{
    struct pnode* queueElts[100000];
    int startpoint;
    int endpoint;
    };

struct typeQueue initializeQueue(){
    struct typeQueue* someQueue = (struct typeQueue*) malloc(sizeof(struct typeQueue));
        if(someQueue == NULL){
            printf ("Malloc failed");
            exit(1);
        }
        someQueue->startpoint = 0;
        someQueue->endpoint = 0;
    };

void enqueue(struct pnode* position, struct typeQueue someQueue){
    }

void dequeue(struct typeQueue someQueue){

}

void printBoard(struct pnode *p){
    int i, j;
    for(i = 0; i < 2; i++){
        for(j = 0; j < 6; j++){
        	if(p->board[i][j] == '1' || p->board[i][j] == '2'
        		|| p->board[i][j] == '3' || p->board[i][j] == '4'
        		|| p->board[i][j] == '5') printf("A ");
            else if(p->board[i][j] == 'X' || p->board[i][j] == 'Y'){
                printf("N ");}
            else printf("%c ",p->board[i][j]);
        }
        printf("\n");
    }
    printf("\n");
}



int main(){
    struct pnode* start = newPos();
    start->next = NULL;
    start->back = NULL;
    start->cost = 0;
    start->piece = ' ';
    start->dir = ' ';
    start->board[0][0] = 'C';
    start->board[0][1] = 'A';
    start->board[0][2] = 'N';
    start->board[0][3] = 'A';
    start->board[0][4] = 'M';
    start->board[0][5] = 'A';
    start->board[1][0] = 'P';
    start->board[1][1] = 'A';
    start->board[1][2] = 'N';
    start->board[1][3] = 'A';
    start->board[1][4] = 'L';
    start->board[1][5] = ' ';
//    printBoard(start);

    struct pnode* solution = newPos();
    solution->next = NULL;
    solution->back = NULL;
    solution->cost = 0;
    solution->piece = ' ';
    solution->dir = ' ';
    solution->board[0][0] = 'P';
    solution->board[0][1] = 'A';
    solution->board[0][2] = 'N';
    solution->board[0][3] = 'A';
    solution->board[0][4] = 'M';
    solution->board[0][5] = 'A';
    solution->board[1][0] = 'C';
    solution->board[1][1] = 'A';
    solution->board[1][2] = 'N';
    solution->board[1][3] = 'A';
    solution->board[1][4] = 'L';
    solution->board[1][5] = ' ';
//    printBoard(solution);

    struct typeQueue daQueue = initializeQueue();
//    enqueue(start,daQueue);
    printf(daQueue.endpoint);
}
