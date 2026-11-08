#include <stdlib.h>
#include <stdio.h>
#define MaxString = 200

typedef char * board[2][6];

board *initial = {{'C','1','X','2','M','3'},
                 {'P','4','Y','5','L',}};

board *solution = {{'P','4','X','2','M','3'},
                    {'C','1','Y','5','L',}};

board * createAStep(board myBoard, int i, int j, int x, int y){
    board* newBoard = malloc(sizeof(board));
	//static board newBoard; 
        int a, b;
        for(a = 0; a < 2; a++){
            for(b = 0; b < 6; b++){
                if(a == i && b == j){
                    newBoard[a][b] = ' ';
                }else if(a == x && b == y){
                    newBoard[a][b] = myBoard[i][j];
                }else newBoard[a][b] = myBoard[a][b];
            }
        }
    return *newBoard;
    }

void printBoard(board someboard){
    int i, j;
    for(i = 0; i < 2; i++){
        for(j = 0; j < 6; j++){
        	if(someboard[i][j] == '1' || someboard[i][j] == '2'
        		|| someboard[i][j] == '3' || someboard[i][j] == '4'
        		|| someboard[i][j] == '5') printf("A "); 
            else if(someboard[i][j] == 'X' || someboard[i][j] == 'Y'){
                printf("N ");}
            else printf("%c ",someboard[i][j]);
        }
        printf("\n");
    }
    printf("\n");
}

int main(){
    printf("\nWelcome to the Panama Canal Puzzle\n\n");
    printBoard(*initial);
    printf("\n");
    board *newBoard;
    newBoard = createAStep(*initial,0,5,1,5);
    printBoard(*newBoard);
    printf("\n");
    printBoard(*solution);
}
