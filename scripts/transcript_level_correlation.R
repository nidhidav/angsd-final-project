library(dplyr)
library(stringr)
library(readr)
library(purrr)
library(tidyr)
library(pheatmap)

# ----------------------------
# 1. Set folder with StringTie GTFs
# ----------------------------
gtf_dir <- "/Users/nidhidav/Documents/weill cornell/angsd/final_proj/stringtie_results/all_gtfs"
files <- list.files(gtf_dir, pattern = "\\.gtf$", full.names = TRUE)

# ----------------------------
# 2. Helper to extract attributes from GTF attribute column
# ----------------------------
extract_attr <- function(attr, key) {
  str_match(attr, paste0(key, ' "([^"]+)"'))[, 2]
}

# ----------------------------
# 3. Read one StringTie GTF and keep transcript rows
# ----------------------------
read_stringtie_gtf <- function(file) {
  gtf <- read_tsv(
    file,
    comment = "#",
    col_names = FALSE,
    show_col_types = FALSE
  )
  
  colnames(gtf) <- c(
    "seqname", "source", "feature", "start", "end",
    "score", "strand", "frame", "attribute"
  )
  
  gtf %>%
    filter(feature == "transcript") %>%
    transmute(
      sample = basename(file) %>%
        str_remove("\\.reeval\\.gtf$") %>%
        str_remove("\\.stringtie\\.gtf$"),
      transcript_id = extract_attr(attribute, "transcript_id"),
      gene_id = extract_attr(attribute, "gene_id"),
      TPM = as.numeric(extract_attr(attribute, "TPM"))
    )
}

# ----------------------------
# 4. Read all files into one table
# ----------------------------
tx_df <- map_dfr(files, read_stringtie_gtf)

# ----------------------------
# 5. Collapse duplicates if present
# ----------------------------
tx_df <- tx_df %>%
  group_by(sample, transcript_id, gene_id) %>%
  summarise(TPM = max(TPM, na.rm = TRUE), .groups = "drop")

# ----------------------------
# 6. Build transcript-by-sample matrix
# ----------------------------
tx_mat <- tx_df %>%
  select(sample, transcript_id, TPM) %>%
  group_by(sample, transcript_id) %>%
  summarise(TPM = max(TPM, na.rm = TRUE), .groups = "drop") %>%
  pivot_wider(names_from = sample, values_from = TPM, values_fill = 0)

tx_mat_df <- as.data.frame(tx_mat)
rownames(tx_mat_df) <- tx_mat_df$transcript_id
tx_mat_df$transcript_id <- NULL

# ----------------------------
# 7. Filter low-expression transcripts
#    keep transcripts with TPM > 1 in at least 2 samples
# ----------------------------
tx_mat_df_filt <- tx_mat_df[
  rowSums(tx_mat_df > 1) >= 2,
]

# ----------------------------
# 8. Log transform
# ----------------------------
log_mat <- log2(tx_mat_df_filt + 1)

# ----------------------------
# 9. Sample correlation matrix
# ----------------------------
cor_mat <- cor(log_mat, method = "spearman")

# ----------------------------
# 10. Build sample metadata from sample names
# ----------------------------
metadata <- data.frame(
  sample = colnames(log_mat),
  cell_line = case_when(
    str_detect(colnames(log_mat), "A549") ~ "A549",
    str_detect(colnames(log_mat), "H9") ~ "H9",
    str_detect(colnames(log_mat), "Hct116|HCT116") ~ "HCT116",
    str_detect(colnames(log_mat), "HEYA8") ~ "HEYA8",
    str_detect(colnames(log_mat), "HepG2") ~ "HepG2",
    str_detect(colnames(log_mat), "K562") ~ "K562",
    TRUE ~ "Other"
  ),
  replicate = str_extract(colnames(log_mat), "R\\d+")
)

rownames(metadata) <- metadata$sample
metadata$sample <- NULL

# ----------------------------
# 11. Plot heatmap
# ----------------------------
pheatmap(
  cor_mat,
  annotation_col = metadata,
  annotation_row = metadata,
  clustering_method = "complete",
  border_color = NA,
  fontsize_row = 10,
  fontsize_col = 10,
  main = "Transcript-level sample correlation"
)
