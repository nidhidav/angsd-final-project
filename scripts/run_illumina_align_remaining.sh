#!/bin/bash
#SBATCH --job-name=illumina_align_remaining
#SBATCH --output=illumina_align_remaining%j.out
#SBATCH --error=illumina_align_remaining%j.err
#SBATCH --partition=angsd_class
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --time=08:00:00

set -euo pipefail

source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate angsd

DATA_DIR="/athena/angsd/scratch/nsd4002/final_project/angsd-final-project/data/Illumina"
OUT_DIR="/athena/angsd/scratch/nsd4002/final_project/angsd-final-project/results/illumina_star"
ALIGN_SCRIPT="/athena/angsd/scratch/nsd4002/final_project/angsd-final-project/scripts/illumina_align.sh"

mkdir -p "${OUT_DIR}"

shopt -s nullglob
r1_files=("${DATA_DIR}"/*_R1.fastq.gz)

if [[ ${#r1_files[@]} -eq 0 ]]; then
  echo "No R1 FASTQs found in ${DATA_DIR}" >&2
  exit 1
fi

for r1 in "${r1_files[@]}"; do
  r2="${r1/_R1.fastq.gz/_R2.fastq.gz}"

  if [[ ! -f "${r2}" ]]; then
    echo "Skipping: missing R2 for ${r1}" >&2
    continue
  fi

  sample="$(basename "${r1}" _R1.fastq.gz)"
  out_prefix="${OUT_DIR}/${sample}_"

  # Consider complete only if STAR wrote both final summary and BAM.
  if [[ -s "${out_prefix}Log.final.out" && -s "${out_prefix}Aligned.sortedByCoord.out.bam" ]]; then
    echo "Skipping completed sample: ${sample}"
    continue
  fi

  echo "Cleaning partial output and rerunning: ${sample}"
  rm -rf "${out_prefix}"*

  echo "Running STAR for ${sample}"
  bash "${ALIGN_SCRIPT}" "${r1}" "${r2}" "${out_prefix}"
done

echo "Remaining Illumina alignments finished."