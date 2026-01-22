#!/bin/bash

#Configuració per MPI: 1 node, 4 tasks, 5 min de temps d'execució
#SBATCH --job-name=montecarlo_test
#SBATCH -p std
#SBATCH --output=out_montecarlo_%j.out
#SBATCH --error=out_montecarlo_%j.err
#SBATCH --ntasks=4
#SBATCH --nodes=1
#SBATCH --time=00:05:00

module purge
module load gcc/13.3.0 openmpi/5.0.3

make >> make.out || exit 1      # Exit if make fails

mpirun ./montecarlo 4 100000000 10

