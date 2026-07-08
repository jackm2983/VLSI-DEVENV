## Setup

Download and install WSL with Ubuntu. 

Clone this whole repo into WSL. 

Install the dependencies:
```bash
sudo apt update && sudo apt full-upgrade -y && sudo apt install -y build-essential git curl wget unzip zip tar gdb htop net-tools man-db lsb-release software-properties-common python3 python3-pip python3-venv cmake valgrind openssh-client nodejs npm default-jdk golang tmux neofetch tree nano vim lsof
```
Then do these commands:
```bash
cd ~/VLSI-DEVENV/docker
./build.sh
./run.sh
```


Use vim or VScode for text editing. 
Type vim filename. Press i to start editing. Esc to go to visual mode. :wq to write and quit. I included some basic functionality like cntrl-A cntrl-C cntrl-V. 


A whole project should be version tracked. Ex. You can upload template-project to a repo for storage and sending to people. In this docker environment you should be able to pull and rebuild it. 

Install the vaporview extension in vscode to view waveforms of simulated designs (ASIC/FPGA).