#!/bin/bash

# Simple Subdomain Lookup Script with Colors
# Uses assetfinder and httprobe to find live subdomains.

# Define color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color
echo -e "${YELLOW}"
cat << "EOF"
_____________________                              _____________________
`-._:  .:'   `:::  .:\           |\__/|           /::  .:'   `:::  .:.-'
    \      :          \          |:   |          /         :       /    
     \     ::    .     `-_______/ ::   \_______-'   .      ::   . /      
      |  :   :: ::'  :   :: ::'  :   :: ::'      :: ::'  :   :: :|       
      |     ;::         ;::         ;::         ;::         ;::  |       
      |  .:'   `:::  .:'   `:::  .:'   `:::  .:'   `:::  .:'   `:|       
      /     :           :           :           :           :    \       
     /______::_____     ::    .     ::    .     ::   _____._::____\      
                   `----._:: ::'  :   :: ::'  _.----'                    
                          `--.       ;::  .--'                           
                              `-. .:'  .-'                               
                                 \    /                             
                                  \  /                                   
                                   \/                                    
EOF
# Banner
echo -e "${CYAN}=============================================${NC}"
echo -e "${CYAN}   Welcome to the Subdomain Lookup Tool!    ${NC}"
echo -e "${CYAN}=============================================${NC}"

# Function to install assetfinder from GitHub or Kali Linux
install_assetfinder() {
    echo -e "${CYAN}[*] Installing assetfinder...${NC}"

    if command -v apt &> /dev/null; then
        echo -e "${CYAN}[*] Detected APT-based system (like Kali Linux). Installing via Kali Linux packages...${NC}"
        sudo apt update
        sudo apt install assetfinder -y
    else
        echo -e "${CYAN}[*] Installing from GitHub release...${NC}"
        curl -sL https://github.com/tomnomnom/assetfinder/releases/latest/download/assetfinder-linux-amd64 -o assetfinder
        chmod +x assetfinder
        sudo mv assetfinder /usr/local/bin/
    fi

    echo -e "${GREEN}[+] assetfinder installed successfully.${NC}"
}

# Function to install httprobe from GitHub
install_httprobe() {
    echo -e "${CYAN}[*] Installing httprobe from GitHub release...${NC}"
    curl -sL https://github.com/tomnomnom/httprobe/releases/latest/download/httprobe-linux-amd64 -o httprobe
    chmod +x httprobe
    sudo mv httprobe /usr/local/bin/
    echo -e "${GREEN}[+] httprobe installed successfully.${NC}"
}

# Function to check if a command exists and install if missing
check_dependency() {
    local cmd=$1
    if ! command -v "$cmd" &> /dev/null; then
        echo -e "${YELLOW}[!] '$cmd' is not installed.${NC}"
        read -p "$(echo -e ${YELLOW}Do you want to install $cmd? "(y/n): "${NC})" choice
        if [[ $choice == "y" || $choice == "Y" ]]; then
            case "$cmd" in
                assetfinder)
                    install_assetfinder
                    ;;
                httprobe)
                    install_httprobe
                    ;;
                *)
                    echo -e "${RED}[!] No installer defined for $cmd${NC}"
                    exit 1
                    ;;
            esac
        else
            echo -e "${RED}[!] Cannot proceed without $cmd. Exiting.${NC}"
            exit 1
        fi
    else
        echo -e "${GREEN}[+] $cmd is installed.${NC}"
    fi
}

# Check dependencies
check_dependency assetfinder
check_dependency httprobe

# Ask user for domain
echo ""
read -p " Enter the domain name (example.com): " domain


# Ask where to save the output file
echo ""
read -p "Enter full path to save the output file (default: ./Subdomains_list.txt): " user_path

# Set default filename if blank
if [[ -z "$user_path" ]]; then
    user_path="./Subdomains_list.txt"
fi

# Create directory if it doesn't exist
output_dir=$(dirname "$user_path")
mkdir -p "$output_dir"

# Start scan
echo ""
echo -e "${CYAN}=============================================${NC}"
echo -e "${CYAN}[*] Finding subdomains for ${YELLOW}$domain${CYAN} ...${NC}"
echo -e "${YELLOW}[!] Please do NOT close or exit this window until the scan is complete.${NC}"
echo -e "${CYAN}=============================================${NC}"
echo ""

# Run subdomain enumeration
echo -e "${CYAN}[*] Running assetfinder and httprobe...${NC}"
assetfinder -subs-only "$domain" | httprobe | sort -u > "$user_path"

# Display results
echo ""
echo -e "${GREEN}[+] Subdomains found:${NC}"
cat "$user_path"

# Done
echo ""
echo -e "${CYAN}=============================================${NC}"
echo -e "${GREEN}[+] Results saved in: ${YELLOW}$(realpath "$user_path")${NC}"
echo -e "${CYAN}=============================================${NC}"

