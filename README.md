System Monitoring Project

Course: Operating Systems – Lab Project
Arab Academy for Science, Technology & Maritime Transport

1-Project Overview

This project implements a system monitoring solution that continuously collects system metrics, logs them, and provides multiple ways to visualize and interact with the data.

The system is designed using Bash scripting, Docker containerization, and Flask-based web visualization, with an additional terminal-based GUI for interactive monitoring.

2- Monitored Metrics

The system monitors the following OS-level resources:

CPU usage

Memory (RAM) consumption

Disk usage

System load average

Historical logs of system activity

NOTE: GPU monitoring was not implemented due to hardware and environment dependency (WSL / containerized environment). The system is designed to be portable and hardware-agnostic.

3-System Architecture

The project is divided into three independent components:

1️⃣ Monitoring Daemon (Bash)

Runs continuously inside a Docker container

Collects system metrics every 5 seconds

Logs results to a shared file

Generates a Markdown system report

2️⃣ Web Dashboard (Flask)

Reads the shared log file

Displays the latest system metrics

Auto-refreshes every 5 seconds

Provides access to the generated system report

3️⃣ Terminal GUI (Dialog+Zenity)

Interactive menu-driven interface

Allows on-demand checks

Displays alerts and logs

Runs directly on the host system

🗂️ Project Structure
system-monitor/
│
├── Dockerfile
├── docker-compose.yml
├── monitor.sh
├── gui_dialog.sh
├── system_log.txt
├── system_report.md
│
└── web/
    ├── app.py
    ├── requirements.txt
    ├── templates/
    │   └── index.html
    └── static/
        └── style.css

4-Installation & Requirements
Required Tools:

Linux (Ubuntu / WSL)

Docker

Docker Compose

Bash

Python 3 

Dialog 


sudo apt install dialog -y

▶️ How to Run the Project
🔹 Start Monitoring + Web Dashboard
sudo docker-compose up


Access the web dashboard:

http://localhost:5000

🔹 Stop All Services
sudo docker-compose down

🔹 Run Terminal GUI
./gui_dialog.sh

📄 Logging & Reporting

system_log.txt

Stores timestamped historical metrics

Updated every 5 seconds

system_report.md

Auto-generated Markdown report

Contains latest metrics and full log history

Downloadable via the web interface

🚨 Alert System

The system generates alerts when:

CPU usage exceeds threshold

RAM usage exceeds threshold

Disk usage becomes critical

Alerts are displayed via the terminal GUI.

🌐 Web Visualization

Flask-based dashboard

Responsive layout

Auto-refreshing metrics

Downloadable system report

🐳 Docker Usage

The project uses Docker Compose to run:

A monitoring container (Bash)

A web container (Flask)

Both containers share log and report files using Docker volumes.

