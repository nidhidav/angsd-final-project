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
bams=("/athena/angsd/scratch/nsd4002/final_project/angsd-final-project/results/illumina_star/"*Aligned.sortedByCoord.out.bam)
if [ ${#bams[@]} -eq 0 ]; then
	echo "No BAM files matched pattern in results/illumina_star" >&2
	exit 1
fi

bash "/athena/angsd/scratch/nsd4002/final_project/angsd-final-project/scripts/feature_counts.sh" "${bams[@]}"   
