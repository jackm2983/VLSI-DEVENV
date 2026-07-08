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

The container mounts the repository root into /home/ubuntu/workspace, so the template project is available at /home/ubuntu/workspace/template-vlsi-project.

If you want to start a new project, use the top-level Makefile to copy the template into a new directory:

```bash
cd ..
make newproj PROJECT=myproject
```