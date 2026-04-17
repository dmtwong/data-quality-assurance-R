library(tidyverse)
library(vroom)
library(digest)

# Schema Audit is needed to ensure no changes
files <- list.files("data/raw", pattern = "\\.csv$", full.names = TRUE)
# files
# ds_1 <- read_csv('data/raw/fir_data_2020.csv')
# head(ds_1, 3)
# col_names <- names(ds_1)
# col_types <- sapply(ds_1, class) |> as.character()
# schema_string <- paste(col_names, col_types, collapse = "|")
# schema_string
# "MARSYEAR numeric|ASSESSMENT_CODE character|MUNICIPALITY_DESC character|MUNID numeric|MSO_NUMBER numeric|SGC_CODE numeric|UT_NUMBER numeric|MTYPE_CODE numeric|TIER_CODE character|LAST_UPDATE_DATE numeric|SCHEDULE_DESC character|SUB_SCHEDULE_DESC character|SCHEDULE_LINE_DESC character|SCHEDULE_COLUMN_DESC character|SLC character|DATATYPE_DESC character|AMOUNT numeric|VALUE_TEXT character"
# schema_tibble <- tibble(col_names, col_types)
# schema_tibble

sanity_check <- function(f) {
  # d_sample <- read_csv(f, show_col_types = FALSE)
  d_sample <- read_csv(f, guess_max = Inf, show_col_types = FALSE) #Guess using all; change smaller if ram issue or using cloud 
  col_names <- names(d_sample)
  col_types <- sapply(d_sample, class) |> as.character()
  total_rows <- nrow(d_sample)
  # schema_tibble <- tibble(col_names, col_types)
  schema_string <- paste(col_names, col_types, collapse = "|")
  
  tibble(
    file_name = basename(f),
    col_count = ncol(d_sample),
    row_count = total_rows,
    schema_hash = digest(schema_string, algo = "md5", serialize = FALSE)
  )
}

audit_report <- map_df(files, sanity_check)
# audit_report
audit_report <- audit_report |>
  mutate(year = as.integer(str_extract(file_name, "\\d{4}"))) |>
  arrange(year) |>
  mutate(
    completeness_vs_peak = round((row_count / max(row_count)) * 100, 2),
    yoy_growth = round(((row_count - lag(row_count)) / lag(row_count)) * 100, 2)
  )
# audit_report

write_csv(audit_report, "data/metadata/data_integrity_audit.csv")
