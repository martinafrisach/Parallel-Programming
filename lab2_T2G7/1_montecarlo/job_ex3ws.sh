#!/bin/bash
#SBATCH --job-name=montecarlo_weak_scaling
#SBATCH -p std
#SBATCH --nodes=1
#SBATCH --time=00:15:00
#SBATCH --output=out_weak_scaling_%j.out
#SBATCH --error=err_weak_scaling_%j.err

module purge
module load gcc/13.3.0 openmpi/5.0.3

make || exit 1

for n in 1 2 4 8 16 32 64 96 128 160 192
do
    total_samples=$((1000000 * n))  # 1 millón de muestras por proceso
    echo "Running with $n processes and $total_samples samples"
    srun --ntasks=$n ./montecarlo 10 $total_samples 42 >> weak_scaling_results.txt
done
