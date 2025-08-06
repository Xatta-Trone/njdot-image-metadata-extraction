# Load necessary packages
library(av)
library(openxlsx)

# Function to extract metadata from a video
extract_metadata <- function(video_file) {
  info <- av_video_info(video_file)
  total_images <- round(info$video$frames / info$video$framerate) # Calculate total images
  data.frame(
    FileName = basename(video_file),
    FilePath = video_file,
    Duration = info$duration,
    Width = info$video$width,
    Height = info$video$height,
    Codec = info$video$codec,
    Frames = info$video$frames,
    Framerate = info$video$framerate,
    Format = info$video$format,
    Total_Images = total_images
    
  )
}

# Folder containing your video files
video_folder <- "C:/Users/ene44/Rowan University/NJDOT Hardened Traffic Paint Markings - TASK 4-FIELD EVALUATIONS OF MEASURED MARKING/TTI/April 2025 Data Collection"

# List all video files in the folder and subfolders
video_files <- list.files(video_folder, pattern = "\\.(mp4|mkv|avi|mov)$", full.names = TRUE, recursive = TRUE)

# Initialize an empty data frame to store metadata
metadata_df <- do.call(rbind, lapply(video_files, extract_metadata))

# Write metadata to an Excel file
output_file <- "video_metadata_info_april.xlsx"
write.xlsx(metadata_df, output_file)

# Print the combined metadata data frame
print(metadata_df)
