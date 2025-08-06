# #### Extract 1 PNG image per second of video. ####
# 
# # Load necessary libraries
# library(av)
# 
# # Sets the working directory to the same folder as the R script is located in.
# setwd(dirname(rstudioapi::getActiveDocumentContext()$path))
# 
# # Define the path to the video file
# video_file <- "videoFolders/I 80 Eb Left Skip _/I 80 Eb Left Skip _ 528ft.avi"  # Replace with the correct path if necessary
# 
# # Define output folder for the frames
# output_folder <- "extracted_frames/"
# dir.create(output_folder, showWarnings = FALSE)
# 
# # Get the video info to calculate frame rate
# info <- av_video_info(video_file)
# duration <- info$duration  # Duration of the video in seconds
# fps <- info$video$framerate  # Frames per second
# 
# # Extract frames (1 frame per second)
# av_video_images(video_file, 
#                 destdir = output_folder, 
#                 format = "png", 
#                 fps = 1)
# 
# cat("Screenshots extracted every second from the video to", output_folder, "\n")

#### Extract data from images "for" loop. ####
# Sets the working directory to the same folder as the R script is located in.
setwd(dirname(rstudioapi::getActiveDocumentContext()$path))
# Load necessary libraries
library(tesseract)
library(stringr)
library(magick)
library(data.table)

# # Define the path to the directory containing the folders
# video_folders_path <- "extracted_frames/"
# 
# # List only the directories (folders) inside the path
# folder_names <- list.dirs(video_folders_path, full.names = FALSE, recursive = FALSE)

name <- "I 80 Eb Right Skip _"
# Define the folder where the images are stored
image_folder <- "extracted_frames_RC/"
image_files <- list.files(image_folder, pattern = "\\.png$", full.names = TRUE)

# Define the OCR engine
eng <- tesseract("eng")

# Initialize an empty list to store the extracted data for each image
data_list <- list()

# Define the whitelist for numeric characters (0-9) as an engine.
eng_digits_only <- tesseract(options = list(tessedit_char_whitelist = "0123456789"))

# Set a custom Tesseract engine with a whitelist for letters, numbers, and spaces
eng_custom <- tesseract(options = list(tessedit_char_whitelist = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 "))

# engine for pageseg_mode 13
engine_13 <- tesseract(options = list(tessedit_char_whitelist = "0123456789/.",tessedit_pageseg_mode = 13))  # Restrict to digits

# engine for pageseg_mode 7
engine_7 <- tesseract(options = list(tessedit_char_whitelist = "0123456789",tessedit_pageseg_mode = 7))  # Restrict to digits

# Function to extract numeric values from an image
extract_numeric_value <- function(img, width, height, x_off, y_off, engine, pattern = "\\d+", reduce_noise = FALSE, noise_radius = 4) {
  # Define the cropping area
  cropped_img <- image_crop(img, geometry_area(width = width, height = height, x_off = x_off, y_off = y_off))
  
  # Perform OCR on the cropped image
  cropped_text <- tesseract::ocr(cropped_img, engine = engine)
  
  # Extract numeric value based on the provided pattern
  extracted_value <- str_extract(cropped_text, pattern)
  
  # Optional: Reduce noise and re-run OCR if value is NA
  if (is.na(extracted_value) && reduce_noise) {
    cropped_text <- tesseract::ocr(magick::image_reducenoise(cropped_img, radius = noise_radius), engine = engine)
    extracted_value <- str_extract(cropped_text, pattern)
  }
  
  return(extracted_value)
}

# Function to extract raw text values from an image
extract_text_value <- function(img, width, height, x_off, y_off, engine, reduce_noise = FALSE, noise_radius = 4) {
  # Define the cropping area
  cropped_img <- image_crop(img, geometry_area(width = width, height = height, x_off = x_off, y_off = y_off))
  
  # Perform OCR on the cropped image
  cropped_text <- tesseract::ocr(cropped_img, engine = engine)
  
  # Optional: Reduce noise and re-run OCR if value is NA or problematic
  if (reduce_noise) {
    cropped_text <- tesseract::ocr(magick::image_reducenoise(cropped_img, radius = noise_radius), engine = engine)
  }
  
  return(str_trim(cropped_text))
}

# Function to extract values from an negated image
extract_negated_value <- function(img, width, height, x_off, y_off) {
  # Define the cropping area
  cropped_img <- image_crop(img, geometry_area(width = width, height = height, x_off = x_off, y_off = y_off))
  
  img_info <- image_info(cropped_img)
  # Extract width and height
  img_width <- img_info$width
  img_height <- img_info$height
  
  cropped_img <- image_resize(cropped_img, paste0(round(img_width *5), "x")) # Increase width proportionally
  
  # Invert the colors of the cropped image
  cropped_img <- image_negate(cropped_img)
  
  # Convert to grayscale, apply threshold, and adjust contrast
  cropped_img <- image_convert(cropped_img, colorspace = "gray") %>%
    image_threshold(threshold = "90%") %>%  # Change threshold value for better distinction
    image_contrast(sharpen = 1)  %>%  # Lower sharpen value for better results
    image_reducenoise(radius = 1)
  
  # Perform OCR on the cropped image
  cropped_text <- tesseract::ocr(cropped_img, engine = engine_13)
  
  # Trim the result to remove unnecessary whitespace or newlines
  extracted_text <- str_trim(cropped_text)
  
  # Print the extracted text for this image
  cat("Extracted negated value:", extracted_text, "\n")
  
  return(extracted_text)
}

# Function to extract values from an non negated image
extract_non_negated_value <- function(img, width, height, x_off, y_off) {
  # Define the cropping area
  cropped_img <- image_crop(img, geometry_area(width = width, height = height, x_off = x_off, y_off = y_off))
  
  img_info <- image_info(cropped_img)
  # Extract width and height
  img_width <- img_info$width
  img_height <- img_info$height
  
  cropped_img <- image_resize(cropped_img, paste0(round(img_width *5), "x")) # Increase width proportionally
  
  # Convert to grayscale, apply threshold, and adjust contrast
  cropped_img <- image_convert(cropped_img, colorspace = "gray") %>%
    image_threshold(threshold = "90%") %>%  # Change threshold value for better distinction
    image_contrast(sharpen = 1) # Lower sharpen value for better results
  
  print(cropped_img)
  
  # Perform OCR on the cropped image
  cropped_text <- tesseract::ocr(cropped_img, engine = engine_7)
  
  # Trim the result to remove unnecessary whitespace or newlines
  extracted_text <- str_trim(cropped_text)
  
  # Print the extracted text for this image
  cat("Extracted value non_negated:", extracted_text, "\n")
  
  return(extracted_text)
}

# Function to extract Std values from an image
extract_rl_value <- function(img, width, height, x_off, y_off) {
  # Define the cropping area
  cropped_img <- image_crop(img, geometry_area(width = width, height = height, x_off = x_off, y_off = y_off))
  
  # Invert the colors of the cropped image
  cropped_img <- image_negate(cropped_img)
  
  # Convert to grayscale, apply threshold, and adjust contrast
  cropped_img <- image_convert(cropped_img, colorspace = "gray") %>%
    image_threshold(threshold = "95%") %>%  # Change threshold value for better distinction
    image_contrast(sharpen = 1)  %>%  # Lower sharpen value for better results
    image_reducenoise(radius = 1)
  
  # Perform OCR on the cropped image
  cropped_text <- tesseract::ocr(cropped_img, engine = engine_13)
  
  # Trim the result to remove unnecessary whitespace or newlines
  extracted_text <- str_trim(cropped_text)
  
  # Print the extracted text for this image
  cat("Extracted RL:", extracted_text, "\n")
  
  return(extracted_text)
}


# Function to format numbers using a user-specified regex pattern
format_number_with_input_pattern <- function(number, pattern="^(\\d{1})(\\d{2})", replacement="\\1.\\2") {
  # Convert the number to a string
  number_str <- as.character(number)
  
  # Check if the number already contains a decimal
  if (grepl("\\.", number_str)) {
    # If there's already a decimal, keep the number unchanged
    formatted_number <- number_str
  } else {
    # Apply the user-specified regex pattern to format the number
    formatted_number <- sub(pattern, replacement, number_str)
  }
  
  # remove numbers after 3 or more position after decimal
  formatted_number <- formatC(as.numeric(formatted_number), format = "f", digits = 2)
  
  # Print and return the formatted number
  cat("Formatted number:", formatted_number, "\n")
  return(formatted_number)
}

# Record the start time
start_time <- Sys.time()

# Loop through each image file
for (i in seq_along(image_files)) {
  
  # Get current image file.
  image_file <- image_files[i]
  
  # Load the image using magick
  img <- image_read(image_file)
  
  # Apply a threshold to convert to pure black and white
  # A higher threshold value (e.g., 50%) will turn more areas to white
  img_bw <-  image_convert(img, colorspace = "gray") %>%
    image_threshold(threshold = "95%") %>%
    image_contrast(sharpen = 100)
  
  if (i == 1)
  {
    # Extract the name from the folder_name
    #name <- folder_names
    
    # Extract Direction value
    direction <- extract_text_value(img_bw, 175, 30, 150, 468, eng)
    
    # Extract Side value
    side <- extract_text_value(img_bw, 175, 30, 150, 500, eng)
    
    # Extract Ref. value
    ref <- extract_text_value(img_bw, 175, 30, 150, 538, eng)
    
    # Extract Date value
    date <- extract_text_value(img_bw, 175, 30, 150, 575, eng)
    
    # Extract Driver value
    driver <- extract_text_value(img_bw, 175, 30, 150, 608, eng)
    
    # Extract Length value
    length <- extract_text_value(img_bw, 175, 30, 150, 643, eng)
    
    # Extract Average Length value
    avg_length <- extract_text_value(img_bw, 185, 30, 150, 678, eng)
    
    # Extract Max value (numeric)
    max <- extract_non_negated_value(img, 64, 22, 305, 52)
    
    # Extract Min value (numeric)
    min <- extract_numeric_value(img_bw, 50, 25, 310, 77, eng, "\\d+")
    
    # Extract Std value (numeric)
    std <- extract_non_negated_value(img, 64, 25, 305, 105)
  }
  
  # Extract RL value
  rl <- extract_rl_value(img, 155, 80, 105, 50)
  
  # Extract Width value
  width <- extract_numeric_value(img_bw, 125, 55, 135, 135, eng, "\\d+\\.\\d{1,2}")
  
  # Extract DC value, with noise reduction if necessary
  dc <- sapply(extract_negated_value(img, 200, 50, 150, 195),format_number_with_input_pattern)
  
  # Extract RRPM value, using digits-only engine, with noise reduction if necessary
  rrpm <- extract_numeric_value(img_bw, 65, 55, 155, 260, eng_digits_only, "\\d+", reduce_noise = TRUE)
  
  # Extract Time value (raw text)
  time <- extract_text_value(img_bw, 130, 30, 1120, 645, eng)
  
  # Extract Driven value (numeric with decimal)
  driven <- extract_numeric_value(img_bw, 130, 30, 1120, 678, eng, "\\d+\\.\\d+")
  
  # Store the extracted values in a list for this image
  data_list[[i]] <- data.frame(
    RL = rl,
    Max = max,
    Min = min,
    Std = std,
    Width = width,
    DC = dc,
    RRPM = rrpm,
    Name = name,
    Direction = direction,
    Side = side,
    Ref = ref,
    Date = date,
    Driver = driver,
    Length = length,
    Avg_Length = avg_length,
    Time = time,
    Driven = driven,
    stringsAsFactors = FALSE
  )
}

# Record the end time
end_time <- Sys.time()

# Calculate and print the time taken for the loop
time_taken <- end_time - start_time
cat("Time taken for loop:", time_taken, "\n")

# Combine all the data into a single data frame
final_df <- do.call(rbind, data_list)

# Write the data.table to a CSV.
fwrite(final_df,"extracted_data_MI_right_2.csv")