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

region_levels   <- levels(factor(store_df$Region))
segment_levels  <- levels(factor(store_df$Segment))
category_levels <- levels(factor(store_df$Category))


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



#* Predict Profit using Region, Segment, Category, and Discount
#* @param Region Region name
#* @param Segment Customer segment 
#* @param Category Product category 
#* @param Discount Discount value 
#* @serializer unboxedJSON
#* @get /pred
function(Region = default_region,
         Segment = default_segment,
         Category = default_category,
         Discount = default_discount,
         res = NULL) {
  discount_val <- suppressWarnings(as.numeric(Discount))
  if (is.na(discount_val)) {
    if (!is.null(res)) res$status <- 400
    return(list(error = "Invalid 'Discount': must be a numeric value."))
  }
  
  region_val   <- as.character(Region)
  segment_val  <- as.character(Segment)
  category_val <- as.character(Category)
  
  newdata <- tibble(
    Region   = factor(region_val, levels = region_levels),
    Segment  = factor(segment_val, levels = segment_levels),
    Category = factor(category_val, levels = category_levels),
    Discount = discount_val
  )
  
  if (anyNA(newdata)) {
    if (!is.null(res)) res$status <- 400
    return(list(
      error = "One or more categorical inputs do not match known training levels.",
      allowed_values = list(
        Region = region_levels,
        Segment = segment_levels,
        Category = category_levels
      )
    ))
  }
  
  tryCatch({
    pred_profit <- predict(final_fit, new_data = newdata)$.pred[[1]]
    
    list(
      predicted_profit = pred_profit,
      inputs = list(
        Region = region_val,
        Segment = segment_val,
        Category = category_val,
        Discount = discount_val
      )
    )
  }, error = function(e) {
    if (!is.null(res)) res$status <- 500
    list(error = paste("Prediction failed:", conditionMessage(e)))
  })
}


# Check /info endpoint:
# httr::GET("http://127.0.0.1:8000/info") |> httr::content(as = "parsed")
#
# Example 1: All default values (most frequent Region, Segment, Category; mean Discount)
# httr::GET("http://127.0.0.1:8000/pred") |> httr::content(as = "parsed")
#
# Example 2: Override Discount and Category while keeping defaults for Region and Segment
# httr::GET(
#   "http://127.0.0.1:8000/pred",
#   query = list(Category = "Technology", Discount = 0.2)
# ) |> httr::content(as = "parsed")
#
# Example 3: Specify all four predictors explicitly
# httr::GET(
#   "http://127.0.0.1:8000/pred",
#   query = list(
#     Region = "West",
#     Segment = "Consumer",
#     Category = "Office Supplies",
#     Discount = 0.15
#   )
# ) |> httr::content(as = "parsed")