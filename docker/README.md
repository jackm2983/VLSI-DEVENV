# Docker workflow

This folder builds the VLSI toolchain image and starts a container that can access the repository contents.

## Files

- Dockerfile defines the toolchain image and copies the helper scripts into the container.
- build.sh builds the image as vlsi-toolchain.
- run.sh starts the container and mounts the repository root into /home/ubuntu/workspace.

## How it works

- The repository root is mounted into the container at /home/ubuntu/workspace.
- The template project is therefore available inside the container at /home/ubuntu/workspace/template-vlsi-project.
- The ASIC, FPGA, and Magic/Xschem folders inside that template can be edited from the host or inside the container.

## Typical usage

```bash
cd docker
./build.sh
./run.sh
```

If Vivado is installed in WSL, the container launcher will automatically detect a common WSL install path and mount it into the container at /tools/xilinx/vivado/2025.2 for the FPGA flow. If your install is not in a standard location, you can still override it explicitly before launching:

```bash
export VIVADO_HOST_PATH=/mnt/c/Xilinx/Vivado/2025.2
./run.sh
```

This makes the Vivado binary available to the FPGA Makefile inside the container without any extra manual mounting steps.

This opens an interactive shell inside the container. The repository root is mounted into /home/ubuntu/workspace, so the template project is available at /home/ubuntu/workspace/template-vlsi-project.

From inside that shell, you can create or rename a project with the top-level Makefile:

```bash
cd /home/ubuntu/workspace
make newproj PROJECT=myproject
make rename SRC=myproject DST=myproject_v2
```

Those commands run inside the container so the project scaffolding is created or renamed in the mounted workspace.