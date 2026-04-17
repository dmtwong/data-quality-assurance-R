rm(list =ls())
# getwd()
# setwd('C:\\Users\\mingt\\Documents')
library(ckanr)
library(tidyverse)
library(stringr)
library(utils)
library(vroom)
# csv in the format of https://efis.fma.csc.gov.on.ca/fir/MultiYearReport/fir_data_<year>.zip
years_to_fetch <- 2020:2024
download_fir <- function(yr){
  zip_url <- paste0("https://efis.fma.csc.gov.on.ca/fir/MultiYearReport/fir_data_", yr, ".zip")
  zip_file <- paste0("data-quality-assurance-R/data/fir_", yr, ".zip")
  message("Processing Year: ", yr)
  tryCatch({
    download.file(zip_url, destfile = zip_file, mode = "wb")
    unzip(zip_file, exdir = "data-quality-assurance-R/data")
    file.remove(zip_file)
    message("extracted CSV for ", yr)
    Sys.sleep(1)
  }, error = function(e) {
    message("failed for year ", yr, ": ", e$message)
  })
}
lapply(years_to_fetch, download_fir)

# Schema Audit is needed to ensure no changes
files <- list.files("data-quality-assurance-R/data", pattern = "\\.csv$", full.names = TRUE)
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

# ds_1 <- read_csv('data-quality-assurance-R/data/fir_data_2020.csv')
# head(ds_1, 3)

# # ??ckanr
# # ?ckanr_setup
# # ?package_show
# # 
# # # finding the resource for fir data
# # ckanr_setup(url = "https://data.ontario.ca")
# # 
# # target_resource <- resource_search(q = "name:FIR")
# # target_resource <- target_resource$results %>%
# #   purrr::keep(~ .x$format == "CSV") %>%
# #   purrr::keep(~ grepl('FIR', .x$name))
# # str(target_resource)
# # target_resource[[1]][['id']] # "0ba84d5e-1532-4c79-8a7f-ad7609a93013"
# # url_1 = target_resource[[1]][['url']] # https://efis.fma.csc.gov.on.ca/fir/MultiYearReport/MYCIndex.html"
# # # ?ckan_fetch
# # ckanr_setup(url = "https://data.ontario.ca")
# # resource_id <- "0ba84d5e-1532-4c79-8a7f-ad7609a93013"
# # res <- resource_show(id = resource_id)
# 
# # res$resource_type
# # 
# # ckanr_setup(res$url)
# tryCatch(
#   { raw_fir_resource <- ckan_fetch(
#     # x = "0ba84d5e-1532-4c79-8a7f-ad7609a93013",
#     # x = res$url, # "https://data.ontario.ca",
#     x = 'https://efis.fma.csc.gov.on.ca/fir/MultiYearReport/MYCIndex.html',
#     store = "disk",
#     path = "data-quality-assurance-R/data/raw.csv",
#     format = "csv"
#     # key = resource_id
#   )
#   message("File saved as raw.csv")
#   }, error = function(e) {
#     message(e$message)
#     }
#   )
# 
# # dir()
# # # turns out even the url attriubte of resource is still pointing to html not csv, need to use regular expression to search 
# # fir_data <- read_csv("data-quality-assurance-R/data/raw_fir_data.csv")
# 
# html_text <- readChar("data-quality-assurance-R/data/raw.csv", file.info("data-quality-assurance-R/data/raw.csv")$size)
# csv_regex <- "https?://[a-zA-Z0-9./_-]+"
# true_data_url <- str_extract_all(html_text, csv_regex)
# 
# true_data_url # number 12 "https://efis.fma.csc.gov.on.ca/fir/index.php/open-data/fir-all-schedule-by-year/"  
# 

