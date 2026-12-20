SHELL := /bin/bash

IMAGE_REPO ?= digitalorganic/ubuntu-python

# Defaults come from the stored version files. If a file is missing,
# fetch the latest version automatically.
UBUNTU_VERSION ?= $(shell cat ubuntu-version.txt 2>/dev/null || ./scripts/latest-version.sh ubuntu)
PYENV_VERSION  ?= $(shell cat pyenv-version.txt 2>/dev/null || ./scripts/latest-version.sh pyenv)
PYTHON_VERSION ?= $(shell cat python-versions.txt 2>/dev/null || ./scripts/latest-version.sh python $(PYENV_VERSION))

# Tag format: os.python (dots removed), e.g. 2604.31411
TAG   ?= $(subst .,,$(UBUNTU_VERSION)).$(subst .,,$(PYTHON_VERSION))
IMAGE ?= $(IMAGE_REPO):$(TAG)

DOCKER_BUILD_FLAGS ?=
DOCKER_PUSH_FLAGS ?=

.PHONY: build image push custom-build update-versions versions shell clean help

build:
	docker build $(DOCKER_BUILD_FLAGS) \
		--build-arg UBUNTU_VERSION=$(UBUNTU_VERSION) \
		--build-arg PYENV_TAG=$(PYENV_VERSION) \
		--build-arg PYTHON_VERSION=$(PYTHON_VERSION) \
		-t $(IMAGE) .

image: build

push: build
	docker push $(DOCKER_PUSH_FLAGS) $(IMAGE)

custom-build:
	./make_custom_build

update-versions:
	./scripts/update-versions.sh

versions:
	@echo "Ubuntu: $(UBUNTU_VERSION)"
	@echo "pyenv:  $(PYENV_VERSION)"
	@echo "Python: $(PYTHON_VERSION)"
	@echo "Image:  $(IMAGE)"

shell:
	docker run --rm -it $(IMAGE) bash

clean:
	docker image rm -f $(IMAGE)

help:
	@echo "Usage: make [target] [VARIABLE=value ...]"
	@echo ""
	@echo "Targets:"
	@echo "  build            Build the image (default)"
	@echo "  push             Build and push the image"
	@echo "  custom-build     Interactive build/push version selector (same as ./make_custom_build)"
	@echo "  update-versions  Fetch and store the latest Ubuntu, pyenv, and Python versions"
	@echo "  versions         Show the selected versions and image tag"
	@echo "  shell            Run bash inside the image"
	@echo "  clean            Remove the local image"
	@echo "  help             Show this help"
	@echo ""
	@echo "Variables:"
	@echo "  UBUNTU_VERSION   Ubuntu version (default: latest LTS from ubuntu-version.txt)"
	@echo "  PYTHON_VERSION   Python version (default: latest supported from python-versions.txt)"
	@echo "  PYENV_VERSION    pyenv version (default: latest from pyenv-version.txt)"
	@echo "  IMAGE_REPO       Image repository (default: $(IMAGE_REPO))"
	@echo "  TAG              Image tag (default: <ubuntu>.<python>, dots removed)"
	@echo "  DOCKER_BUILD_FLAGS / DOCKER_PUSH_FLAGS  Extra docker flags"
	@echo ""
	@echo "Examples:"
	@echo "  make"
	@echo "  make build"
	@echo "  make build UBUNTU_VERSION=24.04 PYTHON_VERSION=3.14.11 PYENV_VERSION=v2.9.1"
	@echo "  make push"
