#include <stdio.h>
#include <stdlib.h>

/** Welcome to P1.
 *
 * Please see the README file for detailed explanations.
 * The order of functions -> Positions, Hash Table, Queue,
 * Stack and finally, game functions including main.
 *
 * @author: Can Nahum
 * COSI 21a - Fall Semester 2014
**/


/*This is the structure of each position */
typedef struct pnode{
    struct pnode *next; /*next pointer for the hash bucket*/
    struct pnode *back; /*position from which this one came*/
    int cost;           /*# of moves it took to get here*/
    char piece;         /*piece that moved to this position*/
    char dir;           /*direction moved to enter this position*/
    char board[2][6];   /*this position's board*/
    }pnode;

/*This is the function that creates a new position structure
and allocates memory to it */
pnode* newPos(){
    pnode* somePos = (pnode*) malloc(sizeof(struct pnode));
       if(somePos == NULL){
           printf ("Malloc for position node failed");
           exit(1);
    }
    somePos->next = NULL;
    somePos->back = NULL;
    somePos->cost = 0;
    return somePos;
}

/*This is the initial board position. I wanted
to take it out of the main so that the code is cleaner */
pnode* startPosition(){
    pnode* start = newPos();
    start->next = NULL;
    start->back = NULL;
    start->cost = 0;
    start->piece = '-';
    start->dir = '-';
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
    return start;
}

/*This is the solution board position. I wanted
to take it out of the main so that the code is cleaner */
pnode* solutionPosition(){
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
    return solution;
}

/*This is a function that prints out a board of a position */
void printPosition(pnode* p){
    if(p->cost == 0){
    	printf("Step %d:\n", p->cost);
    }else{
    	printf("Step %d, Move \"%c\" ", p->cost, p->piece);
    	if(p->dir == 'N') printf("North:\n");
    	else if(p->dir == 'S') printf("South:\n");
    	else if(p->dir == 'E') printf("East:\n");
    	else printf("West:\n");
    }
    int i, j;
    for(i = 0; i < 2; i++){
        for(j = 0; j < 6; j++){
        	printf("%c ",p->board[i][j]);
        }
        printf("\n");
    }
    printf("\n");
}

/*This is a function that checks if two boards are the same.
This will be useful for my main playTheGame function and for hash
table member function. */
char isTheSame(pnode* p, pnode* q){
    int i;
    int j;
    for(i = 0; i < 2; i++){
        for(j = 0; j < 6; j++){
            if(p->board[i][j] != q->board[i][j]){
                return 'f';
            }
        }
    }
    return 't';
}

/*HASH TABLE - This is where all my hash table
related functions and declarations go. */
/* Declare the hash table structure */
typedef struct hashTable{
	pnode* table[100003];
	int sizeOfBucket[100003];
	} hashTable;

/* This initializes the hash table, allocating memory
and makes all pointers NULL for the time being. */
hashTable* initializeHashTable(){
	hashTable* someHashTable = (hashTable*) malloc(sizeof(struct hashTable));
	if (someHashTable == NULL){
		printf("Malloc failed for hash table");
		exit(1);
	}else{
		int i;
		/*Let's assign NULL to each bucket from scratch */
		for(i = 0; i < 100003; i++){
			someHashTable->table[i] = NULL;
			someHashTable->sizeOfBucket[i] = 0;
		}
		return someHashTable;
	}
}

/* The infamous - Hash function: I adjusted my hash function to accommodate a 2 X 6 board */
int H(pnode* p){
    int i;
    int j;
    unsigned int hValue = 0;
    for(i = 0; i < 2; i++){
    	for(j = 0; j < 6; j++){
            hValue = (((hValue * 128 + (int)p->board[i][j]) % 100003) % 100003);
        }
    }
    return hValue;
}

/* The member function will check if a certain position
is already a member of the hash table */
char member(pnode* p, hashTable* someHashTable){
    int h = H(p);
    pnode* traverser = someHashTable->table[h];
    while(traverser != NULL){
        if(isTheSame(p, traverser) == 't'){
            return 't';
        }else{
            traverser = traverser->next;
        }
    }
    return'f';
}

/* This inserts the position onto the hash table if
member returns 'f' - f for false */
void insertToHash(pnode* p, hashTable* someHashTable){
    if(member(p, someHashTable) =='f'){
        int h = H(p);
        pnode* q = someHashTable->table[h];
        if(q == NULL){
            someHashTable->table[h] = p;
        }else{
            while (q->next != NULL){
            p->next = NULL;
                q = q->next;
            }
            q->next = p;
            p->next = NULL;
        }
        someHashTable->sizeOfBucket[h]++;
    }
}

/*This is a function that prints out all the elements
hashed onto the hash table. */
void printHash(hashTable* someHashTable){
    int i;
    pnode* p;
    for(i = 0; i <100003; i++){
    	p = someHashTable->table[i];
    	while(p != NULL){
    		printPosition(p);
    		p = p->next;
    	}
    }
}

/*The next few functions will help me get my statistics
required for this assignment. */
int totalHashed(hashTable* someHashTable){
    int i;
    int amount = 0;
    for(i = 0; i < 100003; i++){
        amount = amount + someHashTable->sizeOfBucket[i];
    }
    return amount;
}

int emptyBuckets(hashTable* someHashTable){
    int count = 0;
    int i;
    for(i = 0; i < 100003; i++){
        if(someHashTable->sizeOfBucket[i] == 0){
            count++;
        }
    }
    return count;
}

int oneItemBuckets(hashTable* someHashTable){
	int count = 0;
	int i;
	for(i = 0; i < 100003; i++){
		if(someHashTable->sizeOfBucket[i] == 1){
			count++;
		}
	}
	return count;
}

int maxHashBucket(hashTable* someHashTable){
    int max;
    int i;
    max = someHashTable->sizeOfBucket[0];
    for(i = 0; i < 100003; i++){
        if(someHashTable->sizeOfBucket[i] > max){
            max = someHashTable->sizeOfBucket[i];
        }
    }
    return max;
}
/* This concludes my Hash Table functions */

/* QUEUE - This is where my queue related functions go */
/* This is my queue structure */
typedef struct queue{
    pnode* queueElts[50000];
    int startPoint;
    int endPoint;
    int size;
    int max;
    }queue;

/*This initializes the queue. I do this only once so I
could have done it in main but I wanted the code to look
clean */
queue* initializeQueue(){
    queue* someQueue = (queue*) malloc(sizeof(struct queue));
        if(someQueue == NULL){
            printf ("Malloc for queue failed");
            exit(1);
        }
        someQueue->startPoint = 0;
        someQueue->endPoint = 0;
        someQueue->size = 0;
        someQueue->max = 0;
    return someQueue;
}

/* This is how we add a position to the queue */
void enqueue(pnode* position, queue* someQueue){
    someQueue->queueElts[someQueue->endPoint] = position;
    someQueue->endPoint=(someQueue->endPoint + 1) % 50000;
    someQueue->size++;
    if(someQueue->size > someQueue->max){
    	someQueue->max = someQueue->size;
    }
}

/* Here I check if my queue is full */
char qFull(queue* someQueue){
    return ((someQueue->size >= 50000) ? 't' : 'f');
}

/* Here I check if my queue is empty */
char qEmpty(queue* someQueue){
    return ((someQueue->size == 0) ? 't' : 'f');
}

/* In this next function I return the head position of
the queue for processing; then I decrement the size of
the queue for tracking and I increment the index of the
head of the queue */
pnode* dequeue(queue* someQueue){
    if(qEmpty(someQueue) == 't'){
        printf("the queue is empty\n");
        return NULL;
    }else{
        pnode* temp = someQueue->queueElts[someQueue->startPoint];
        someQueue->startPoint = (someQueue->startPoint + 1) % 50000;
        someQueue->size--;
        return temp;
    }
}

/* I wrote a function that prints out all elements of the queue */
void printTheQueue(queue* someQueue){
    int i;
    for(i = someQueue->startPoint; i < someQueue->endPoint; (i = i+1)){
        printPosition(someQueue->queueElts[i]);
    }
    printf("There are %d items in the queue", someQueue->endPoint - someQueue->startPoint);
}
/* End of all the queue functions */

/* STACK - Here I start a stack that will print out the
final strategy of the puzzle one step at a time */
/* create the stack */
typedef struct stack{
    pnode* stack[50];
    int top;
    int size;
    }stack;

/* Initialize the stack */
stack* initializeStack(){
    stack* someStack = (stack*) malloc(sizeof(stack));
    if(someStack == NULL){
    	printf("Malloc for Stack failed");
    	exit(1);
    }else{
    	someStack->top = 0;
    	someStack->size = 0;
    }
    return someStack;
}

void push(pnode* position, stack* someStack){
    if(someStack->size == 50){
        printf("the stack is full");
    }else{
        someStack->stack[someStack->top] = position;
        someStack->top++;
        someStack->size++;
    }
}

pnode* pop(stack* someStack){
	if(someStack->top == 0){
		printf("The stack is empty\n");
		return NULL;
	}else{
		pnode* temp = someStack->stack[someStack->top-1];
		someStack->stack[someStack->top] = NULL;
		someStack->top--;
		someStack->size--;
        return temp;
	}
}

void printStack(stack* someStack){
	while(someStack->size != 0){
		printPosition(pop(someStack));
	}
}
/* This concludes all the stack related functions */

/* GAME FUNCTIONS */
/* This function takes in a position from the queue and
determines what positions I can obtain from it by moving
the tiles */
void stepAndEnqueue(pnode* p, queue* myQueue, hashTable* myHT){
    int a;
    int b;
    int i;
    int j;
    /* loop to find the position of the empty tile */
    for(i = 0; i < 2; i++){
        for(j = 0; j < 6; j++){
            if(p->board[i][j] == ' '){
                a = i;
                b = j;
            }
        }
    }

    /* common move -> North or South */
    pnode* p1 = newPos();
    p1->back = p;
    p1->cost = p->cost + 1;
    if(a == 0){
        p1->dir = 'N';
    }else p1->dir = 'S';

    for(i = 0; i < 2; i++){
        for(j = 0; j < 6; j++){
            p1->board[i][j] = p->board[i][j];
        }
    }
    p1->board[a][b] = p1->board[(a + 1) % 2][b];
    p1->board[(a + 1) % 2][b] = ' ';
    p1->piece = p1->board[a][b];

    if(member(p1,myHT) == 'f'){
    	enqueue(p1,myQueue);
    }

    /* now the second move. If the empty tile is
    on the left or the right edge, then there is
    only one more possible move in addition to p1*/
    if(b % 5 == 0){
        pnode* p2 = newPos();
        p2->back = p;
        p2->cost = p->cost + 1;

        for(i = 0; i < 2; i++){
            for(j = 0; j < 6; j++){
                p2->board[i][j] = p->board[i][j];
            }
        }

        if(b == 5){
            p2->dir = 'E';
            p2->board[a][b] = p2->board[a][b - 1];
            p2->piece = p2->board[a][b];
            p2->board[a][b - 1] = ' ';
        }else{
            p2->dir = 'W';
            p2->board[a][b] = p2->board[a][b + 1];
            p2->piece = p2->board[a][b];
            p2->board[a][b + 1] = ' ';
        }
        if(member(p2, myHT) == 'f'){
            enqueue(p2, myQueue);
        }

    }else{

    /* if the empty tile is not on the right or left
    edge, then there are two more possible moves */
        pnode* p2 = newPos();
        p2->back = p;
        p2->cost = p->cost + 1;
        pnode* p3 = newPos();
        p3->back = p;
        p3->cost = p->cost + 1;

        for(i = 0; i < 2; i++){
            for(j = 0; j < 6; j++){
                p2->board[i][j] = p->board[i][j];
                p3->board[i][j] = p->board[i][j];
            }
        }

        p2->board[a][b] = p2->board[a][b + 1];
        p2->dir = 'W';
        p2->piece = p2->board[a][b];
        p2->board[a][b + 1] = ' ';
        if(member(p2, myHT) == 'f'){
            enqueue(p2, myQueue);
        }

        p3->board[a][b] = p3->board[a][b - 1];
        p3->dir = 'E';
        p3->piece = p3->board[a][b];
        p3->board[a][b - 1] = ' ';
        if(member(p3, myHT) == 'f'){
            enqueue(p3, myQueue);
        }
    }
}

/* This is the while loop that plays the game */
void playTheGame(pnode* solution, stack* myStack, queue* myQueue,hashTable* myHT){
    pnode* p = dequeue(myQueue);
    while(isTheSame(p, solution) == 'f'){
        insertToHash(p, myHT);
        stepAndEnqueue(p, myQueue, myHT);
        while(member(p,myHT) == 't'){
            p = dequeue(myQueue);
        }
    }
    insertToHash(p, myHT);

    /* The solution is found, now let's push the
    sequence onto the stack */
    while(p != NULL){
        push(p, myStack);
        p = p->back;
    }
}

int main(){
    /*main function - initialize all data structures */
    pnode* initial = startPosition();
    pnode* solution = solutionPosition();
    queue* daQueue = initializeQueue();
    stack* daStack = initializeStack();
    hashTable* daHash = initializeHashTable();

    /* Enqueue the starting position, and play the game */
    enqueue(initial,daQueue);
    playTheGame(solution, daStack, daQueue, daHash);

    /* Print the solution and the statistics of the program */
    printf("Solution Steps:\n");
    printStack(daStack);

    /* Print the statistics */
    printf("Number of items in the hash table: %d\n", totalHashed(daHash));
    printf("Number of empty hash table buckets: %d\n", emptyBuckets(daHash));
    printf("Number of hash table buckets with only one item: %d\n", oneItemBuckets(daHash));
    printf("Maximum number of items in largest hash bucket: %d\n", maxHashBucket(daHash));
    printf("Number of positions in the queue in the end: %d\n", daQueue->size);
    printf("Maximum number of positions ever in the queue: %d\n", daQueue->max);

    return 0;
}
