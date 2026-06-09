#!/usr/bin/env bash

# Check if smartctl is installed
if ! command -v smartctl &> /dev/null; then
    echo "Error: smartctl is not installed. Please install smartmontools."
    exit 1
fi

# 1. Ask the user for the target disk directly
read -p "Enter the disk name to check (e.g., sda, sdb, nvme0n1): " DISK_NAME
echo ""

# Validate user input
if [ -z "$DISK_NAME" ]; then
    echo "Error: No disk name provided."
    exit 1
fi

# Establish full path
DISK_PATH="/dev/$DISK_NAME"

# Check if the device exists
if [ ! -b "$DISK_PATH" ]; then
    echo "Error: Device $DISK_PATH does not exist."
    exit 1
fi

# Run smartctl once and store it in a variable
SMART_DATA=$(sudo smartctl -a "$DISK_PATH" 2>/dev/null)

if [ -z "$SMART_DATA" ]; then
    echo "Error: Failed to retrieve SMART data. Check permissions or drive compatibility."
    exit 1
fi

# 2. Extract and format the requested fields cleanly
MODEL=$(echo "$SMART_DATA" | grep -i "Product:" | awk -F: '{print $2}' | xargs)
SERIAL=$(echo "$SMART_DATA" | grep -i "Serial number:" | awk -F: '{print $2}' | xargs)
GROWN_DEFECTS=$(echo "$SMART_DATA" | grep -i "Elements in grown defect list" | awk -F: '{print $2}' | xargs)

# Extract total uncorrected errors for read, write, and verify lines (grabbing the last column)
UNCORRECTED_READ=$(echo "$SMART_DATA" | grep -E "^read:" | awk '{print $NF}')
UNCORRECTED_WRITE=$(echo "$SMART_DATA" | grep -E "^write:" | awk '{print $NF}')
UNCORRECTED_VERIFY=$(echo "$SMART_DATA" | grep -E "^verify:" | awk '{print $NF}')

# Fallback defaults if fields are empty
[ -z "$MODEL" ] && MODEL="Unknown"
[ -z "$SERIAL" ] && SERIAL="Unknown"
[ -z "$GROWN_DEFECTS" ] && GROWN_DEFECTS="0"
[ -z "$UNCORRECTED_READ" ] && UNCORRECTED_READ="0"
[ -z "$UNCORRECTED_WRITE" ] && UNCORRECTED_WRITE="0"
[ -z "$UNCORRECTED_VERIFY" ] && UNCORRECTED_VERIFY="0"

# 3. Output the pretty layout and raw report
echo "Device Model: $MODEL"
echo "Serial Number: $SERIAL"
echo "Elements in grown defect list: $GROWN_DEFECTS"
echo "Total uncorrected errors (Read): $UNCORRECTED_READ"
echo "Total uncorrected errors (Write): $UNCORRECTED_WRITE"
echo "Total uncorrected errors (Verify): $UNCORRECTED_VERIFY"
echo ""
echo "FULL SMART REPORT:"
echo "$SMART_DATA"

