CC = nvc
CFLAGS = -fast -acc=gpu -gpu=managed -Minfo=accel
OBJ = partis_oacc_uni_mem

all:
	$(CC) $(OBJ).c -o $(OBJ) $(CFLAGS)

clean:
	rm -f $(OBJ)
