CC = nvc
CFLAGS = -fast -acc=gpu -gpu=cc90 -Minfo=accel
OBJ = partis_oacc_prog_managed

all:
	$(CC) $(OBJ).c -o $(OBJ) $(CFLAGS)

clean:
	rm -f $(OBJ)
