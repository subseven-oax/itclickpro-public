#!/bin/bash

# ==============================================================================
# Install-Fonts.sh
#   Downloads a ZIP of fonts and installs the .ttf/.otf files into ~/Library/Fonts.
#
# Set FONT_ZIP_URL (currently a placeholder). Make it executable first: chmod +x Install-Fonts.sh
#
# Author  : <confirm>
# Updated : <yyyy-mm-dd>
# Tested  : <confirm>
# Context : Intune shell script for macOS, or run manually; run-as user or root: <confirm>
# Requires: macOS, internet access to the ZIP URL
# Link    : https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/MacOS
# ==============================================================================

# URL of the ZIP file containing fonts
FONT_ZIP_URL="https://example.com/path/to/fonts.zip"

# Temporary directory to download and extract the ZIP file
TEMP_DIR=$(mktemp -d)

# Download the ZIP file
curl -L -o "$TEMP_DIR/fonts.zip" "$FONT_ZIP_URL"

# Extract the ZIP file
unzip "$TEMP_DIR/fonts.zip" -d "$TEMP_DIR"

# Create the Fonts directory if it doesn't exist
FONT_DIR="$HOME/Library/Fonts"
mkdir -p "$FONT_DIR"

# Move the extracted fonts to the Fonts directory
find "$TEMP_DIR" -name "*.ttf" -or -name "*.otf" -exec mv {} "$FONT_DIR" \;

# Clean up the temporary directory
rm -rf "$TEMP_DIR"

echo "Fonts installed successfully."