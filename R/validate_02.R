library(tidyverse)
library(vroom)

# Schema Audit is needed to ensure no changes
files <- list.files("data/raw", pattern = "\\.csv$", full.names = TRUE)
files

sanity_check <- function(f) {
  d_headers <- read_csv(f, n_max = 10, show_col_types = FALSE)
  total_rows <- vroom_lines(f) |> length()
  tibble(
    file_name = basename(f),
    col_count = ncol(d_headers),
    row_count = total_rows - 1 # Subtract 1 for the header row
  )
}

audit_results <- map_df(files, sanity_check)
audit_results
