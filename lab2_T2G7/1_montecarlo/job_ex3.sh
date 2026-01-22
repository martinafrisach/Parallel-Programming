#!/bin/bash
#SBATCH --job-name=montecarlo_scaling
#SBATCH -p std
#SBATCH --nodes=1
#SBATCH --time=00:10:00
#SBATCH --output=out_scaling_%j_%t.out
#SBATCH --error=err_scaling_%j_%t.err

module purge
module load gcc/13.3.0 openmpi/5.0.3

make || exit 1

for n in 1 2 4 8 16 32 64 96 128 160 192
do
    echo "Running with $n processes"
    srun --ntasks=$n ./montecarlo 10 100000000 42 >> scaling_results.txt
done
