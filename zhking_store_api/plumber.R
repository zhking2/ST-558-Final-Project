library(plumber)
library(dplyr)
library(tidymodels)
library(ranger)
library(httr)

#* @apiTitle Superstore Profit Prediction API
#* @apiDescription Predicts Profit from Region, Segment, Category, and Discount, and provides project info.


# Load Data & Final Fitted Model

store_df <- readRDS("../data/store_df.rds")
final_fit <- readRDS("../data/final_fit.rds")

get_mode <- function(x) {
  x_clean <- x[!is.na(x)]
  names(sort(table(as.character(x_clean)), decreasing = TRUE))[1]
}

default_region   <- get_mode(store_df$Region)
default_segment  <- get_mode(store_df$Segment)
default_category <- get_mode(store_df$Category)
default_discount <- mean(store_df$Discount, na.rm = TRUE)


# /info Endpoint (No Inputs)

#* Return developer name and rendered GitHub Pages URL
#* @serializer unboxedJSON
#* @get /info
function() {
  list(
    message = paste(
      "Model API created by Zoe King.",
      "Rendered GitHub Pages site: https://zhking2.github.io/ST-558-Final-Project/documents/Model%20Building.html/"
    ),
    name = "Zoe King",
    github_pages_url = "https://zhking2.github.io/ST-558-Final-Project/documents/Model%20Building.html/"
  )
}
