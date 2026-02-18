#!/bin/bash

# ==============================
# Automated Attendance Tracker Setup
# Infrastructure as Code Deployment Script
# ==============================

# -------- GLOBAL VARIABLES --------
PROJECT_NAME=""
PROJECT_DIR=""
ARCHIVE_NAME=""

# -------- CLEANUP FUNCTION --------
cleanup() {
    echo ""
    echo "Interrupt detected. Archiving project..."

    if [ -d "$PROJECT_DIR" ]; then
        tar -czf "${ARCHIVE_NAME}.tar.gz" "$PROJECT_DIR"
        echo "Archive created: ${ARCHIVE_NAME}.tar.gz"

        rm -rf "$PROJECT_DIR"
        echo "Incomplete directory removed."
    fi

    exit 1
}

trap cleanup SIGINT

# -------- USER INPUT --------
echo "Enter a name for your attendance tracker project (e.g., Math101):"
read input_name

if [ -z "$input_name" ]; then
    echo "Project name cannot be empty."
    exit 1
fi

PROJECT_NAME="attendance_tracker_${input_name}"
PROJECT_DIR="$PROJECT_NAME"
ARCHIVE_NAME="${PROJECT_NAME}_archive"

# -------- CREATE DIRECTORY STRUCTURE --------
if [ -d "$PROJECT_DIR" ]; then
    echo "Directory '${PROJECT_DIR}' already exists. Choose a different name."
    exit 1
fi

mkdir -p "$PROJECT_DIR/Helpers"
mkdir -p "$PROJECT_DIR/reports"

echo "Directory structure created."

# -------- GENERATE attendance_checker.py --------
cat <<EOF > "$PROJECT_DIR/attendance_checker.py"
import csv
import json
import os
from datetime import datetime

def run_attendance_check():
    with open('Helpers/config.json', 'r') as f:
        config = json.load(f)

    if os.path.exists('reports/reports.log'):
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        os.rename('reports/reports.log', f'reports/reports_{timestamp}.log.archive')

    with open('Helpers/assets.csv', mode='r') as f, open('reports/reports.log', 'w') as log:
        reader = csv.DictReader(f)
        total_sessions = config['total_sessions']

        log.write(f"--- Attendance Report Run: {datetime.now()} ---\\n")

        for row in reader:
            name = row['Names']
            email = row['Email']
            attended = int(row['Attendance Count'])

            attendance_pct = (attended / total_sessions) * 100

            message = ""
            if attendance_pct < config['thresholds']['failure']:
                message = f"URGENT: {name}, your attendance is {attendance_pct:.1f}%. You will fail this class."
            elif attendance_pct < config['thresholds']['warning']:
                message = f"WARNING: {name}, your attendance is {attendance_pct:.1f}%. Please be careful."

            if message:
                if config['run_mode'] == "live":
                    log.write(f"[{datetime.now()}] ALERT SENT TO {email}: {message}\\n")
                    print(f"Logged alert for {name}")
                else:
                    print(f"[DRY RUN] Email to {email}: {message}")

if __name__ == "__main__":
    run_attendance_check()
EOF

# -------- GENERATE assets.csv --------
cat <<EOF > "$PROJECT_DIR/Helpers/assets.csv"
Email,Names,Attendance Count,Absence Count
alice@example.com,Alice Johnson,14,1
bob@example.com,Bob Smith,7,8
charlie@example.com,Charlie Davis,4,11
diana@example.com,Diana Prince,15,0
EOF

# -------- GENERATE config.json --------
cat <<EOF > "$PROJECT_DIR/Helpers/config.json"
{
    "thresholds": {
        "warning": 75,
        "failure": 50
    },
    "run_mode": "live",
    "total_sessions": 15
}
EOF

# -------- CREATE reports.log --------
touch "$PROJECT_DIR/reports/reports.log"

echo "All project files generated."

# -------- CONFIGURATION PROMPT --------
echo ""
echo "Would you like to update attendance thresholds? (y/n)"
read update_choice

if [[ "$update_choice" == "y" || "$update_choice" == "Y" ]]; then

    echo "Enter Warning Threshold (default 75):"
    read warning

    echo "Enter Failure Threshold (default 50):"
    read failure

    if ! [[ "$warning" =~ ^[0-9]+$ ]] || ! [[ "$failure" =~ ^[0-9]+$ ]]; then
        echo "Thresholds must be numeric."
        exit 1
    fi

    sed -i "s/\"warning\": [0-9]*/\"warning\": $warning/" "$PROJECT_DIR/Helpers/config.json"
    sed -i "s/\"failure\": [0-9]*/\"failure\": $failure/" "$PROJECT_DIR/Helpers/config.json"

    echo "Thresholds updated."
fi

# -------- ENVIRONMENT VALIDATION --------
echo ""
echo "Performing health check for required tools..."

if command -v python3 &> /dev/null; then
    python3 --version
    echo "Python3 detected."
else
    echo "WARNING: python3 is not installed."
fi

# -------- STRUCTURE VALIDATION --------
if [ -f "$PROJECT_DIR/attendance_checker.py" ] &&
   [ -f "$PROJECT_DIR/Helpers/assets.csv" ] &&
   [ -f "$PROJECT_DIR/Helpers/config.json" ] &&
   [ -f "$PROJECT_DIR/reports/reports.log" ]; then
    echo "Directory structure verified."
else
    echo "Structure validation failed."
    exit 1
fi

echo ""
echo "Project setup completed successfully!"
