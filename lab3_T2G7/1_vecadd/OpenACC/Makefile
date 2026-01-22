CC= nvc
CFLAGS= -fast -acc=gpu -Minfo=all
OBJ= vecadd_openACC

all:
	$(CC) $(OBJ).c -o $(OBJ) $(CFLAGS)

clean:
	rm -f $(OBJ)
