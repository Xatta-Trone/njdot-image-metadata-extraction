# Load necessary libraries
library(av)
library(fs)

# Folder path
input_folder <- "C:/Users/xuw12/Rowan University/NJDOT Hardened Traffic Paint Markings - Documents/TASK 4-FIELD EVALUATIONS OF MEASURED MARKING/TTI/December 2023 Data Collection/Mobile Retro data videos and maps"  # Replace with the correct input folder path
output_folder <- "C:/Users/xuw12/OneDrive - Texas State University/videoExtraction/All frames"  # Replace with the correct output folder path

# Function to extract frames from video and maintain folder structure
extract_frames <- function(video_path, output_folder_base) {
  # Get the relative path of the video (relative to the input folder)
  rel_video_path <- path_rel(video_path, start = input_folder)
  
  # Extract the directory and the video file name without extension
  video_dir <- path_dir(rel_video_path)
  video_name <- path_ext_remove(path_file(video_path))  # Extract the video name without extension
  
  # Create a folder for each video inside its original structure
  video_output_folder <- path(output_folder_base, video_dir, video_name)
  
  # Create the output folder if it doesn't exist
  dir.create(video_output_folder, recursive = TRUE, showWarnings = FALSE)
  
  # Get video info to determine the frame rate and duration
  info <- av_video_info(video_path)
  fps <- info$video$framerate
  duration <- info$duration
  
  # Extract one frame per second and store in the specific folder for that video
  av_video_images(video_path, 
                  destdir = video_output_folder, 
                  format = "png", 
                  fps = 1)
  
  # Print out the full path of the video after extraction is complete
  cat("Extraction complete for video:", video_path, "\n")
}

# Get list of all video files recursively from the input folder
video_files <- dir_ls(input_folder, recurse = TRUE, glob = "*.avi")

for (video_file in video_files) {
  extract_frames(video_file, output_folder)
}

cat("All videos processed. Images are saved in:", output_folder, "\n")
