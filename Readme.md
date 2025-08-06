# NJDOT Image Extraction Tools

A collection of R scripts for processing and analyzing traffic paint marking videos.

## Scripts

### 1. `0_extract_metadata_MI.R`
- Extracts metadata from video files including duration, resolution, codec information
- Saves metadata to Excel files
- Uses `av` package for video processing

### 2. `0_application_MI_Right.R`
- Processes extracted frames using OCR
- Extracts RL values, width measurements, and other data
- Uses tesseract for text recognition
- Saves results to CSV

### 3. `00_extract_frames_MI.R`
- Extracts 1 frame per second from videos
- Maintains folder structure
- Saves frames as PNG files

## Dependencies

```r
library(av)
library(openxlsx)
library(tesseract)
library(stringr)
library(magick)
library(data.table)
library(fs)
```

## Usage

1. Extract video metadata:
```sh
Rscript 0_extract_metadata_MI.R
```

2. Extract frames from videos:
```sh
Rscript 00_extract_frames_MI.R
```

3. Process extracted frames:
```sh
Rscript 0_application_MI_Right.R
```

## Output

- Video metadata is saved to Excel files
- Extracted frames are saved as PNG files
- Processed data is exported to CSV files

## File Structure

```
├── 0_application_MI_Right.R    # Frame processing and OCR
├── 0_extract_metadata_MI.R     # Video metadata extraction
└── 00_extract_frames_MI.R      # Frame extraction