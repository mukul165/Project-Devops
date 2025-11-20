https://github.com/mukul165/Project-Devops

# Project DevOps – Server Stats Script

This project contains a simple Bash script, `server-stats.sh`, that displays basic server performance statistics.  
You can run it on a Linux server to quickly see CPU, memory, disk usage, and top resource-consuming processes.

---

## Features

The script shows:

1. **Basic System Info**
   - Hostname  
   - Date & Time  
   - Uptime

2. **CPU Usage**
   - Overall CPU usage (percentage)

3. **Memory Usage**
   - Total memory
   - Used vs Free memory
   - Usage percentages
   - Buffers/Cache
   - Available memory

4. **Disk Usage**
   - Per-filesystem usage (size, used, percentage, mount point)
   - Total disk usage summary

5. **Top Processes**
   - Top 5 processes by **CPU** usage
   - Top 5 processes by **memory** usage

---

## Requirements

This script is intended for **Linux** systems.

It uses standard Linux commands:

- `bash`
- `hostname`
- `date`
- `uptime`
- `top`
- `free`
- `df`
- `ps`
- `awk`, `sed`

> ⚠️ Note: If you run this inside **Git Bash on Windows**, some commands like `uptime`, `top`, and `free` may not be available or may behave differently.  
> For full functionality, run it on a real Linux environment (VM, WSL, or a Linux server).

---

## Usage

1. Clone the repository:

   ```bash
   git clone git@github.com:mukul165/Project-Devops.git
   cd Project-Devops
chmod +x server-stats.sh
./server-stats.sh
