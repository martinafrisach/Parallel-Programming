#!/bin/bash
#SBATCH --job-name=matmul_gpu
#SBATCH --output=matmul_gpu_%j.out
#SBATCH --error=matmul_gpu_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --gres=gpu:1
#SBATCH --mem=4G
#SBATCH --time=00:15:00
#SBATCH --partition=gpu

module purge
module load nvhpc/24.9

make clean
make

for N in 128 256 512 1024 2048
do
        echo "Running matrix multiplication with size $N"
        ./matmul $N 1
done