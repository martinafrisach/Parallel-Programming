#!/bin/bash
#SBATCH --job-name=oacc_prog_managed
#SBATCH -p gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=1
#SBATCH --output=out_prog_managed_%j.out
#SBATCH --error=err_prog_managed_%j.err
#SBATCH --time=00:05:00

module load nvhpc/24.9

make >> make.out || exit 1

PARTICLES=1000000
WRITE_FLAG=0

nsys profile -o profile_prog_managed_%j ./partis_oacc_prog_managed $PARTICLES $WRITE_FLAG
