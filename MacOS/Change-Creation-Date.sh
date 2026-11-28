#!/bin/bash

# ==============================================================================
# Change-Creation-Date.sh
#   Sets a file's creation date from a yyyymmdd_hhmmss filename (e.g. 20241109_163451.jpg).
#
# Useful for photos and videos copied from online sources, which otherwise get the download date.
#
# Author  : Victor Valentin
# Updated : 22-11-2024
# Tested  : Yes, on Macbook Pro M1
# Context : Run manually in Terminal
# Requires: macOS (BSD date and touch), sudo
# Link    : https://github.com/subseven-oax/itclickpro-public/tree/main/MacOS
# ==============================================================================

# To use this script:
# Save it to a file, for example, change-creation-date.sh
# Make the script executable by running chmod +x change-creation-date.sh
# Run the script with the files you want to change as arguments, like this:
# ./change-creation-date.sh 20240807_171958.jpg
# If you need to change the date on multiple files do the following:
# Type (without the quotation marks but make sure there is a space at the end) './change-creation-date.sh '
# Open finder to locate your files, select all files you wish to change the creation date and drag them to the Terminal window, finally press Enter and wait

# Function to change the file creation date
change_creation_date() {
    local file="$1"
    local filename=$(basename "$file")
    
    # Extract date and time from the filename
    local date_part=${filename:0:8}
    local time_part=${filename:9:6}
    
    # Format date and time
    local formatted_date="${date_part:0:4}-${date_part:4:2}-${date_part:6:2}"
    local formatted_time="${time_part:0:2}:${time_part:2:2}:${time_part:4:2}"
    
    # Combine date and time
    local new_creation_date="${formatted_date} ${formatted_time}"
    
    # Change the file creation date
    sudo touch -t "$(date -j -f "%Y-%m-%d %H:%M:%S" "$new_creation_date" +"%Y%m%d%H%M.%S")" "$file"
}

# Loop through all files passed as arguments
for file in "$@"; do
    change_creation_date "$file"
done