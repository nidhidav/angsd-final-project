library(dplyr)
library(tidyr)
library(pheatmap)
library(stringr)

# 1. Sum transcript TPMs to gene TPMs
gene_df <- tx_df %>%
  group_by(sample, gene_id) %>%
  summarise(TPM = sum(TPM, na.rm = TRUE), .groups = "drop")

# 2. Make gene x sample matrix
gene_mat <- gene_df %>%
  pivot_wider(names_from = sample, values_from = TPM, values_fill = 0)

gene_mat_df <- as.data.frame(gene_mat)
rownames(gene_mat_df) <- gene_mat_df$gene_id
gene_mat_df$gene_id <- NULL

# 3. Filter low-expression genes
gene_mat_df_filt <- gene_mat_df[
  rowSums(gene_mat_df > 5) >= 2,
]

# 4. Log transform
gene_log_mat <- log2(gene_mat_df_filt + 1)

# 5. Correlation matrix
gene_cor_mat <- cor(gene_log_mat, method = "spearman")

# 6. Metadata
metadata <- data.frame(
  sample = colnames(gene_log_mat),
  cell_line = case_when(
    str_detect(colnames(gene_log_mat), "A549") ~ "A549",
    str_detect(colnames(gene_log_mat), "H9") ~ "H9",
    str_detect(colnames(gene_log_mat), "Hct116|HCT116") ~ "HCT116",
    str_detect(colnames(gene_log_mat), "HEYA8") ~ "HEYA8",
    str_detect(colnames(gene_log_mat), "HepG2") ~ "HepG2",
    str_detect(colnames(gene_log_mat), "K562") ~ "K562",
    TRUE ~ "Other"
  ),
  replicate = str_extract(colnames(gene_log_mat), "R\\d+"),
  platform = case_when(
    str_detect(colnames(gene_log_mat), "Illumina") ~ "short_read",
    TRUE ~ "long_read"
  )
)

rownames(metadata) <- metadata$sample
metadata$sample <- NULL

# 7. Plot heatmap
pheatmap(
  gene_cor_mat,
  annotation_col = metadata,
  annotation_row = metadata,
  clustering_method = "complete",
  border_color = NA,
  fontsize_row = 9,
  fontsize_col = 9,
  main = "Gene-level sample correlation"
)
