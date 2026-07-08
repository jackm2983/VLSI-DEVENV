SHELL := /bin/bash

TEMPLATE_DIR := template-vlsi-project
PROJECT ?= $(project_name)
REPO_ROOT := $(CURDIR)
REPLACE_SCRIPT := $(REPO_ROOT)/scripts/replace_project_references.py

.PHONY: help newproj rename

help:
	@echo "VLSI Dev Environment"
	@echo ""
	@echo "Targets:"
	@echo "  make newproj PROJECT=myproj      Create a new project from $(TEMPLATE_DIR)"
	@echo "  make rename SRC=oldname DST=newname"
	@echo "  make help                       Show this help"

newproj:
	@if [ -z "$(PROJECT)" ]; then \
		echo "Usage: make newproj PROJECT=myproject"; \
		echo "Example: make newproj PROJECT=adc_top"; \
		exit 1; \
	fi
	@if [ -e "$(PROJECT)" ]; then \
		echo "Error: $(PROJECT) already exists"; \
		exit 1; \
	fi
	@if [ ! -d "$(TEMPLATE_DIR)" ]; then \
		echo "Error: template directory $(TEMPLATE_DIR) not found"; \
		exit 1; \
	fi
	@echo "Creating project '$(PROJECT)' from $(TEMPLATE_DIR)"
	@mkdir -p "$(PROJECT)"
	@cp -R "$(TEMPLATE_DIR)/." "$(PROJECT)/"
	@python3 "$(REPLACE_SCRIPT)" --root "$(PROJECT)" --old-name "template-vlsi-project" --new-name "$(PROJECT)"
	@python3 "$(REPLACE_SCRIPT)" --root "$(PROJECT)" --old-name "fpga_project" --new-name "$(PROJECT)"
	@echo "Created $(PROJECT) at $(REPO_ROOT)/$(PROJECT)"
	@echo "Next: customize the files under $(PROJECT)/ as needed."

rename:
	@if [ -z "$(SRC)" ] || [ -z "$(DST)" ]; then \
		echo "Usage: make rename SRC=oldname DST=newname"; \
		exit 1; \
	fi
	@if [ ! -e "$(SRC)" ]; then \
		echo "Error: source project '$(SRC)' does not exist"; \
		exit 1; \
	fi
	@if [ -e "$(DST)" ]; then \
		echo "Error: destination project '$(DST)' already exists"; \
		exit 1; \
	fi
	@mv "$(SRC)" "$(DST)"
	@python3 "$(REPLACE_SCRIPT)" --root "$(DST)" --old-name "$(SRC)" --new-name "$(DST)"
	@python3 "$(REPLACE_SCRIPT)" --root "$(DST)" --old-name "template-vlsi-project" --new-name "$(DST)"
	@python3 "$(REPLACE_SCRIPT)" --root "$(DST)" --old-name "fpga_project" --new-name "$(DST)"
	@echo "Renamed project '$(SRC)' to '$(DST)'"
