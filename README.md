# Automated Attendance Tracker

## Overview

The Automated Attendance Tracker is a shell-based Infrastructure as Code (IaC) deployment system that bootstraps a Python-powered attendance monitoring tool.

This project demonstrates:

- Shell scripting automation
- Project bootstrapping
- Configuration management
- Logging and archiving
- Python integration
- Threshold-based alert logic

The system automatically generates a complete attendance tracking environment and evaluates student attendance against configurable thresholds.

---

## Project Structure

After running the setup script, the following structure is created:


attendance_tracker_<project_name>/
│
├── attendance_checker.py
├── Helpers/
│ ├── assets.csv
│ └── config.json
└── reports/
└── reports.log


### File Descriptions

- `attendance_checker.py`  
  Python script that processes attendance records and generates alerts.

- `Helpers/assets.csv`  
  Contains student attendance data.

- `Helpers/config.json`  
  Stores configurable thresholds and system settings.

- `reports/reports.log`  
  Stores generated attendance alerts.

---

## Features

- Automated directory and file generation using Bash
- Interrupt-safe setup using signal trapping
- Configurable warning and failure thresholds
- Automatic log archiving with timestamps
- Live mode and dry-run mode support
- Environment validation for Python3

---

## How It Works

1. The shell script prompts for a project name.
2. It creates the required directory structure.
3. It auto-generates:
   - Python processing script
   - CSV attendance dataset
   - JSON configuration file
   - Log file
4. It validates the environment.
5. The Python script:
   - Reads attendance records
   - Calculates attendance percentage
   - Compares results against thresholds
   - Logs warnings or failure alerts






Configuration setup video link (https://www.loom.com/share/bbfe64618a9540bf829cdd6c3b226003)
