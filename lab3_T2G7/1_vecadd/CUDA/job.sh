#!/bin/bash
#SBATCH --job-name=vecadd_cuda
#SBATCH --output=vecadd_out_%j.txt
#SBATCH --error=vecadd_err_%j.txt
#SBATCH --partition=gpu
#SBATCH --cpus-per-task=1
#SBATCH --nodes=1
#SBATCH --ntasks=4
#SBATCH --gres=gpu:1
#SBATCH --time=00:10:00
#SBATCH --gres=gpu:1


module load nvhpc/24.9

make >> make.out || exit 1

./vecadd_CUDA 10000000