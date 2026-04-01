featureCounts \
  -T 8 \
  -a /athena/angsd/scratch/nsd4002/final_project/angsd-final-project/data/gtf/gencode.v44.annotation.gtf.gz \
  -o illumina_gene_counts.txt \
  -t exon \
  -g gene_id \
  -p \
  -s 2 \
  --countReadPairs \
  "$@"