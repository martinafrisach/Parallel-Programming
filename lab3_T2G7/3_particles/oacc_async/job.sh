#!/bin/bash
#SBATCH --job-name=partis_oacc_async
#SBATCH -p gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=1
#SBATCH --output=out_async_%j.out
#SBATCH --error=err_async_%j.err
#SBATCH --time=00:05:00

module load nvhpc/24.9

make >> make.out || exit 1

PARTICLES=1000000
WRITE_FLAG=0

nsys profile -o particles_oacc_async%j ./particles_oacc_async $PARTICLES $WRITE_FLAG
