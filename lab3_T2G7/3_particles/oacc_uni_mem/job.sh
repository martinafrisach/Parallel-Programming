#!/bin/bash
#SBATCH --job-name=partis_oacc_uni_mem
#SBATCH -p gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=1
#SBATCH --output=out_uni_mem_%j.out
#SBATCH --error=err_uni_mem_%j.err
#SBATCH --time=00:05:00

module load nvhpc/24.9

make >> make.out || exit 1

PARTICLES=320000
WRITE_FLAG=0

nsys profile -o profile_uni_mem_%j ./partis_oacc_uni_mem $PARTICLES $WRITE_FLAG
