#!/bin/bash

# ASCII Art for Akmal's Panel
ascii_art="
       _    _       _             
      / \  | | __ _| |_ ___  _ __ 
     / _ \ | |/ _\` | __/ _ \| '__|
    / ___ \| | (_| | || (_) | |   
   /_/   \_\_|\__,_|\__\___/|_|   
                                   
"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

# Clear the screen
clear

# Function to display messages with color
echo_message() {
  echo -e "${GREEN}[*] $1${NC}"
}

# Check if the script is run as root
if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}Please run this script as root.${NC}"
  exit 1
fi

echo -e "${CYAN}$ascii_art${NC}"

echo_message "Installing Dependencies"

# Update package list and install dependencies
apt update
apt install -y curl software-properties-common
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt install -y nodejs git

echo_message "Dependencies Installed"

echo_message "Setting Up Akmal's Panel"

# Create directory, clone repository, and install files
mkdir -p akmal_panel
cd akmal_panel || { echo_message "Failed to change directory to akmal_panel"; exit 1; }
git clone https://github.com/achul123/panel5.git
cd panel5 || { echo_message "Failed to change directory to panel5"; exit 1; }
npm install

echo_message "Panel Files Installed"

# Run setup scripts
echo_message "Initializing the Panel"
npm run seed
npm run createUser

# Start the application with PM2
echo_message "Starting the Panel with PM2"
npm install -g pm2
pm2 start index.js

echo_message "Akmal's Panel Started on Port 3001"

# ASCII Art Animation
lines=$(tput lines)
ascii_height=6
max_position=$((lines - ascii_height))

if ((max_position <= 0)); then
  echo_message "Terminal too small for animation."
  exit 1
fi

# Animation function
clear_and_print() {
  clear
  for ((i = 0; i < $1; i++)); do
    echo
  done
  echo -e "$ascii_art"
}

# Animate the ASCII art
direction="down"
position=0
frame_time=0.016
frames_per_move=6
frame_counter=0
start_time=$(date +%s)

while true; do
  elapsed_time=$(( $(date +%s) - start_time ))
  if ((elapsed_time >= 10)); then
    break
  fi

  clear_and_print "$position"
  ((frame_counter++))
  if ((frame_counter % frames_per_move == 0)); then
    if [[ $direction == "down" ]]; then
      ((position++))
      if ((position >= max_position)); then
        direction="up"
      fi
    else
      ((position--))
      if ((position <= 0)); then
        direction="down"
      fi
    fi
  fi

  sleep "$frame_time"
done

# Final message
clear
echo -e "${CYAN}* Made by Akmal${NC}"
