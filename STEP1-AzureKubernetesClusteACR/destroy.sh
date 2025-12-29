#!/bin/bash

# Exit immediately if any command fails
set -e

# Check if a folder name was provided
if [ -z "$1" ]; then
    echo "Usage: $0 <folder_name>"
    exit 1
fi

FOLDER="$1"

# Check if the folder exists
if [ ! -d "./setups/$FOLDER" ]; then
    echo "Error: Folder '$FOLDER' does not exist."
    exit 1
fi

# Move all files from the folder to the current directory
echo "Copying files from $FOLDER to current directory..."
moved_files=()
shopt -s dotglob  # include hidden files
for file in "$FOLDER"/*; do
    if [ -e "$file" ]; then
        cp -r "$file" .
        moved_files+=("$(basename "$file")")
    fi
done
shopt -u dotglob

# Initialize Terraform
echo "Running: terraform init -reconfigure"
terraform init -reconfigure

# Destroy Terraform-managed infrastructure
echo "Running: terraform destroy --auto-approve"
terraform destroy --auto-approve

# Delete only the files that were moved from the folder
echo "Cleaning up moved files..."
for file in "${moved_files[@]}"; do
    rm -rf "$file"
done

echo "Done."
