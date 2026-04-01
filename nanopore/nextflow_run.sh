#!/bin/bash
#SBATCH --job-name=nextflow_nanopore
#SBATCH --output=nextflow_nanopore%j.out
#SBATCH --error=nextflow_nanopore%j.err
#SBATCH --partition=angsd_class
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --time=08:00:00

source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate nanoseq-runner

nextflow run nf-core/nanoseq \
    --input samplesheet.csv \
    --protocol directRNA \
    --skip_demultiplexing \
    --skip_fusion_analysis \
    -profile singularity \
    -c lowmem_fastqc.config \
    -resume
