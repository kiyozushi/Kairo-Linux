#!/usr/bin/env bash

set -euo pipefail

# Navigate to the project root
cd "$(dirname "$0")/.."

echo "================================"
echo "     Kairo Linux ISO Builder"
echo "================================"

# Validate the profile
echo "Checking configuration..."
bash -n profile/profiledef.sh

# Prepare build directories
mkdir -p work out
run=$(mktemp -d "$PWD/work/build.XXXXXXXX")

# Build the ISO
echo "Building Kairo Linux..."

sudo mkarchiso \
    -v \
    -r \
    -w "$run/tmp" \
    -o "$PWD/out" \
    "$PWD/profile" 2>&1 | tee "$run/build.log"

echo "================================"
echo "     Build completed!"
echo "================================"

ls -lh out/