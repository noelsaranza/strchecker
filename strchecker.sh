#!/usr/bin/env bash

# Ask for the disk name
read -p "Enter the disk name to check: " DISK_NAME
echo ""

DISK_PATH="/dev/$DISK_NAME"

# Pull the smart data into memory
SMART_DATA=$(sudo smartctl -a "$DISK_PATH" 2>/dev/null)

if [ -z "$SMART_DATA" ]; then
    echo "Error: Could not retrieve data for $DISK_NAME."
    exit 1
fi

# Parse fields exactly from the text output
MODEL=$(echo "$SMART_DATA" | grep -i "Product:" | awk -F: '{print $2}' | xargs)
SERIAL=$(echo "$SMART_DATA" | grep -i "Serial number:" | awk -F: '{print $2}' | xargs)
GROWN_DEFECTS=$(echo "$SMART_DATA" | grep -i "Elements in grown defect list:" | awk -F: '{print $2}' | xargs)

# Target the specific rows starting with the exact lowercase words in the log
UNCORRECTED_READ=$(echo "$SMART_DATA" | grep -E "^read:[[:space:]]" | awk '{print $NF}')
UNCORRECTED_WRITE=$(echo "$SMART_DATA" | grep -E "^write:[[:space:]]" | awk '{print $NF}')
UNCORRECTED_VERIFY=$(echo "$SMART_DATA" | grep -E "^verify:[[:space:]]" | awk '{print $NF}')

# Print ONLY the requested information
echo "Device Model: $MODEL"
echo "Serial Number: $SERIAL"
echo "Elements in grown defect list: $GROWN_DEFECTS"
echo "Total uncorrected errors (Read): ${UNCORRECTED_READ:-0}"
echo "Total uncorrected errors (Write): ${UNCORRECTED_WRITE:-0}"
echo "Total uncorrected errors (Verify): ${UNCORRECTED_VERIFY:-0}"

