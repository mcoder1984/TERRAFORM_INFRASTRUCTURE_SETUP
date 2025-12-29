#!/usr/bin/env bash

# Exit on error, unset vars, and failed pipes
set -euo pipefail

# Check if a folder name was provided
if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <folder_name>"
  exit 1
fi

FOLDER="$1"
SOURCE_DIR="./setups/$FOLDER"

# Check if the folder exists
if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "Error: Folder '$SOURCE_DIR' does not exist."
  exit 1
fi

echo "Copying files from $SOURCE_DIR to $(pwd)..."

# Track which items already existed so we don't delete them later
declare -A existed_before=()
shopt -s dotglob nullglob  # include hidden files, and ignore unmatched globs

for file in "$SOURCE_DIR"/*; do
  base="$(basename "$file")"
  if [[ -e "$base" ]]; then
    existed_before["$base"]=1
  fi
done

# Copy files
moved_files=()
for file in "$SOURCE_DIR"/*; do
  cp -r -- "$file" .
  moved_files+=("$(basename "$file")")
done
shopt -u dotglob nullglob

# Initialize Terraform
echo "Running: terraform init -reconfigure"
terraform init -reconfigure

# Destroy Terraform-managed infrastructure
echo "Running: terraform destroy --auto-approve"
terraform destroy --auto-approve

# Delete only the files that were newly added by the copy
echo "Cleaning up moved files..."
for base in "${moved_files[@]}"; do
  if [[ -z "${existed_before[$base]+x}" ]]; then
    rm -rf -- "$base"
  fi
done

echo "Done."
