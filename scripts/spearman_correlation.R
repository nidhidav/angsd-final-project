calc_cor <- function(mat, sample_info) {
  results <- list()
  
  samples <- colnames(mat)
  
  for (i in 1:(length(samples)-1)) {
    for (j in (i+1):length(samples)) {
      
      s1 <- samples[i]
      s2 <- samples[j]
      
      cl1 <- sample_info[s1, "cell_line"]
      cl2 <- sample_info[s2, "cell_line"]
      
      if (cl1 != cl2) next
      
      v1 <- mat[, s1]
      v2 <- mat[, s2]
      
      if (length(v1) < 10) next
      if (sd(v1) == 0 || sd(v2) == 0) next
      
      cor_val <- cor(v1, v2, method = "spearman")
      
      p1 <- sample_info[s1, "platform"]
      p2 <- sample_info[s2, "platform"]
      
      pair_type <- case_when(
        p1 == "long_read" & p2 == "long_read" ~ "Long vs long",
        p1 == "short_read" & p2 == "short_read" ~ "Short vs short",
        TRUE ~ "Long vs short"
      )
      
      results[[length(results) + 1]] <- data.frame(
        sample1 = s1,
        sample2 = s2,
        cell_line = cl1,
        pair_type = pair_type,
        spearman = cor_val
      )
    }
  }
  
  bind_rows(results)
}

tx_cor_df <- calc_cor(log_mat, metadata)
tx_cor_df$level <- "Transcript"

gene_cor_df <- calc_cor(gene_log_mat, metadata)
gene_cor_df$level <- "Gene"
all_cor <- bind_rows(gene_cor_df, tx_cor_df)
all_cor$pair_type <- factor(
  all_cor$pair_type,
  levels = c("Long vs long", "Short vs short", "Long vs short")
)

all_cor$level <- factor(
  all_cor$level,
  levels = c("Gene", "Transcript")
)

library(ggplot2)

ggplot(all_cor, aes(x = pair_type, y = spearman, fill = level)) +
  geom_boxplot(position = position_dodge(width = 0.8), outlier.shape = NA) +
  geom_jitter(
    position = position_jitterdodge(jitter.width = 0.15, dodge.width = 0.8),
    alpha = 0.3,
    size = 1
  ) +
  theme_classic(base_size = 14) +
  labs(
    x = NULL,
    y = "Spearman correlation",
    fill = "Level"
  )

