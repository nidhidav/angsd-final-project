featureCounts \
  -T 8 \
  -a /athena/angsd/scratch/nsd4002/final_project/angsd-final-project/data/gtf/gencode.v44.annotation.gtf.gz \
  -o /athena/angsd/scratch/nsd4002/final_project/angsd-final-project/results/ont_gene_counts.txt \
  -L \
  -t exon \
  -g gene_id \
  /athena/angsd/scratch/nsd4002/final_project/angsd-final-project/nanopore/results/minimap2/*.sorted.bam \
  