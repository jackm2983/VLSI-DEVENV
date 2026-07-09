# VLSI Dev Environment

This repository combines a reusable Docker-based VLSI toolchain with a starter project tree for ASIC, FPGA, and Magic/Xschem work.

## What is in this repository

- docker/ contains the container image definition and scripts used to build and launch the development environment.
- template-vlsi-project/ is a reusable project template that can be copied, renamed, or customized for your own work.
- When you create a project from the template, you can remove an ASIC, FPGA, or MagicAndSpice folder from that copied project if you do not need it.

## Prerequisites

- WSL 2 with Ubuntu
- Docker Desktop with WSL integration enabled
- Vivado 2024.2 installed in WSL (optional, but if present it must be 2024.2)

## Setup

1. Install WSL and Ubuntu, then clone this repository into your WSL filesystem.
2. Install the base packages needed for Git, build tools, and the container workflow:

```bash
sudo apt update && sudo apt full-upgrade -y && sudo apt install -y build-essential git curl wget unzip zip tar gdb htop net-tools man-db lsb-release software-properties-common python3 python3-pip python3-venv cmake valgrind openssh-client nodejs npm default-jdk golang tmux neofetch tree nano vim lsof
```

3. Build and launch the container from the repository root or from the docker/ directory:

```bash
cd ~/VLSI-DEVENV/docker
./build.sh
./run.sh
```

4. Inside the container, work from /home/ubuntu/workspace. The template project is available there as /home/ubuntu/workspace/template-vlsi-project.

5. If you want to create a new project from the template, use the top-level Makefile:

```bash
cd ~/VLSI-DEVENV
make newproj PROJECT=myproject
```

6. To rename an existing project directory, use:

```bash
cd ~/VLSI-DEVENV
make rename SRC=myproject DST=myproject_v2
```

## Repository layout

- docker/ - Docker build/run scripts and addon files
- template-vlsi-project/ASIC/ - ASIC RTL, simulation, synthesis, and script placeholders
- template-vlsi-project/FPGA/ - FPGA RTL, scripts, and simulation placeholders
- template-vlsi-project/MagicAndSpice/ - Magic/Xschem configuration files

## How the workflow works

- The Docker container mounts the repository root into /home/ubuntu/workspace.
- The template project is available at /home/ubuntu/workspace/template-vlsi-project.
- You can copy that directory to a new project folder and keep each project under version control.

## Notes

- Use vim or VS Code for editing. In vim, press i to enter insert mode, Esc to return to normal mode, and :wq to save and exit.
- Install the VaporView extension in VS Code to view waveforms for ASIC or FPGA simulations.