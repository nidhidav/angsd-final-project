library(ggplot2)
library(dplyr)
library(tibble)

run_pca_plot <- function(mat, metadata, title) {
  
  # PCA on samples (transpose!)
  pca <- prcomp(t(mat), scale. = TRUE)
  
  pca_df <- data.frame(
    sample = rownames(pca$x),
    PC1 = pca$x[,1],
    PC2 = pca$x[,2]
  ) %>%
    left_join(
      rownames_to_column(metadata, "sample"),
      by = "sample"
    )
  
  # % variance explained
  var_exp <- summary(pca)$importance[2, 1:2]
  
  ggplot(pca_df, aes(PC1, PC2)) +
    geom_point(aes(color = cell_line, shape = platform), size = 3) +
    theme_classic(base_size = 14) +
    labs(
      title = title,
      x = paste0("PC1 (", round(var_exp[1]*100, 1), "%)"),
      y = paste0("PC2 (", round(var_exp[2]*100, 1), "%)")
    )
}

p_tx <- run_pca_plot(log_mat, metadata, "Transcript-level PCA")
p_tx

p_gene <- run_pca_plot(gene_log_mat, metadata, "Gene-level PCA")
p_gene

