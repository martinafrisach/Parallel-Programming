CC=nvcc
OBJ=matmul
CFLAGS=-O2 -Xcompiler -Wall -std=c++11 \
       -gencode arch=compute_70,code=sm_70 \
       -gencode arch=compute_80,code=sm_80 \
       -gencode arch=compute_86,code=sm_86 \
       -gencode arch=compute_89,code=sm_89 \
       -gencode arch=compute_90,code=sm_90 \
       -lineinfo

LDFLAGS=-lcublas

all: $(OBJ)

$(OBJ): $(OBJ).cu
        $(CC) $(CFLAGS) $< -o $@ $(LDFLAGS)

clean:
        rm -f $(OBJ)