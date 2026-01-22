#!/bin/bash
#SBATCH --job-name=secuencial
#SBATCH -p std
#SBATCH --cpus-per-task=1
#SBATCH --time=00:05:00
#SBATCH --output=out_seq_%j.out
#SBATCH --error=out_seq_%j.err

module load nvhpc/24.9

make >> make.out || exit 1

./particle_simulation_seq 100000 1
