#!/bin/bash
#SBATCH --job-name=illumina_align
#SBATCH --output=illumina_align%j.out
#SBATCH --error=illumina_align%j.err
#SBATCH --partition=angsd_class
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --time=08:00:00


source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate angsd
DATA_DIR="/athena/angsd/scratch/nsd4002/final_project/angsd-final-project/data/Illumina"
OUT_DIR="/athena/angsd/scratch/nsd4002/final_project/angsd-final-project/results/illumina_star"
ALIGN_SCRIPT="/athena/angsd/scratch/nsd4002/final_project/angsd-final-project/scripts/illumina_align.sh"
mkdir -p "${OUT_DIR}"


r1_files=("${DATA_DIR}"/*_R1.fastq.gz)
r2_files=("${DATA_DIR}"/*_R2.fastq.gz)

for r1 in "${r1_files[@]}"; do
  r2="${r1/_R1.fastq.gz/_R2.fastq.gz}"

  sample="$(basename "${r1}" _R1.fastq.gz)"
  out_prefix="${OUT_DIR}/${sample}_"

  echo "Running STAR for ${sample}"
  bash "${ALIGN_SCRIPT}" "${r1}" "${r2}" "${out_prefix}"
done

echo "All available Illumina pairs processed. Outputs are in ${OUT_DIR}"