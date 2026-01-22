#!/bin/bash
#SBATCH --job-name=vecadd_seq
#SBATCH --output=vecadd_seq_out_%j.txt
#SBATCH --error=vecadd_seq_err_%j.txt
#SBATCH --time=00:05:00

# Compilar usando el Makefile
make clean
make

# Ejecutar el programa secuencial con 10 millones de elementos
./vecadd_seq 10000000
