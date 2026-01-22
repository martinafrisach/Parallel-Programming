#!/bin/bash
#SBATCH --job-name=vecadd_openACC
#SBATCH --output=vecadd_oacc_out_%j.txt
#SBATCH --error=vecadd_oacc_err_%j.txt
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=1
#SBATCH --nodes=1
#SBATCH --time=00:10:00

# Cargar el compilador NVHPC con soporte OpenACC
module purge
module load nvhpc/24.9

# Compilar usando el Makefile
make clean
make

# Ejecutar el programa con N elementos
./vecadd_openACC 10000000
