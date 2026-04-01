#!/bin/bash
#SBATCH --job-name=feature_counts
#SBATCH --output=feature_counts%j.out
#SBATCH --error=feature_counts%j.err
#SBATCH --partition=angsd_class
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --time=08:00:00

source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate angsd

shopt -s nullglob
bams=("/athena/angsd/scratch/nsd4002/final_project/angsd-final-project/nanopore/results/minimap2/"*sorted.bam)
if [ ${#bams[@]} -eq 0 ]; then
	echo "No BAM files matched pattern in results/nanopore/minimap2" >&2
	exit 1
fi

bash "/athena/angsd/scratch/nsd4002/final_project/angsd-final-project/scripts/feature_counts_ont.sh"  
