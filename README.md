# docker-ubuntu-pyenv

Docker image based on **Ubuntu 26.04** with **Python 3.15.3** installed and managed via
[pyenv](https://github.com/pyenv/pyenv).

Maintained by [Digital Organic](https://digital.organic).

- **Image:** `digitalorganic/ubuntu-python:2604.3153` (current default build)
- **Docker Hub:** https://hub.docker.com/r/digitalorganic/ubuntu-python
- **Website:** https://digital.organic

## What's included

| Component      | Version / Details                                  |
| -------------- | -------------------------------------------------- |
| Base OS        | Ubuntu 26.04 (configurable)                        |
| Python         | 3.15.3 (configurable)                              |
| pyenv          | v2.9.1 (configurable)                              |
| pip            | Latest (upgraded at build time)                    |
| `PYENV_ROOT`   | `/opt/pyenv`                                       |
| Default user   | `root`                                             |
| Locale         | `C.UTF-8` (`LANG` and `LC_ALL`)                    |

The image includes the system libraries needed to build and run Python with the
standard extensions (SSL, SQLite, LZMA, bz2, curses, tkinter, ctypes, etc.).
No project-specific Python packages are preinstalled.

`python` and `pip` resolve to the pyenv-installed Python via `/opt/pyenv/shims`.

## Tags — how to choose

Tags are **OS + Python version** (`os.python`), with the dots removed:

| Tag | Ubuntu | Python |
| --- | ------ | ------ |
| `2604.3153` | 26.04 | 3.15.3 |
| `2604.31411` | 26.04 | 3.14.11 |
| `2604.314` | 26.04 | 3.14 |
| `2604.313` | 26.04 | 3.13 |

See all available tags: https://hub.docker.com/r/digitalorganic/ubuntu-python/tags

## Usage

```bash
# Pull the tag for your OS + Python version
docker pull digitalorganic/ubuntu-python:2604.3153

docker run --rm -it digitalorganic/ubuntu-python:2604.3153 python --version
# Python 3.15.3

docker run --rm -it digitalorganic/ubuntu-python:2604.3153 bash
```

Use it as a base image in a `Dockerfile`:

```dockerfile
FROM digitalorganic/ubuntu-python:2604.3153

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .
CMD ["python", "app.py"]
```

## Build with Makefile

```bash
# Show the selected versions and resulting image tag
make versions

# Build using the versions stored in the version files
make

# Build with selected versions
make build UBUNTU_VERSION=24.04 PYTHON_VERSION=3.14.11 PYENV_VERSION=v2.9.1

# Build and push
make push

# Run bash inside the built image
make shell

# Remove the local image
make clean
```

Run `make help` to see all targets, variables, and examples.

### Interactive custom build

For a guided build, run the interactive script:

```bash
./make_custom_build
# or
make custom-build
```

It will:

1. List available **Ubuntu**, **pyenv**, and **Python** versions (newest first) and let you select one by number or type a version.
2. Show the selected versions, resulting tag, and image name for confirmation.
3. Ask before building the image.
4. Ask before pushing the image to Docker Hub.

You can also browse versions directly:

```bash
./scripts/list-versions.sh ubuntu
./scripts/list-versions.sh pyenv
./scripts/list-versions.sh python v2.9.1
```

### Version files (default selection)

The Makefile reads defaults from these files:

| File | Stores |
| ---- | ------ |
| `ubuntu-version.txt` | Ubuntu version, e.g. `26.04` |
| `pyenv-version.txt` | pyenv version, e.g. `v2.9.1` |
| `python-versions.txt` | Python version, e.g. `3.15.3` |

You can edit these files directly to change the default selection, or pass
`UBUNTU_VERSION`, `PYTHON_VERSION`, and `PYENV_VERSION` variables to `make`.
If a version file is missing, the Makefile fetches the latest version automatically.

### Update to latest versions

```bash
# Fetch the latest versions and store them in the version files
make update-versions

# Or query individual latest versions
./scripts/latest-version.sh ubuntu   # latest Ubuntu LTS
./scripts/latest-version.sh pyenv    # latest pyenv tag
./scripts/latest-version.sh python   # latest stable Python supported by pyenv
./scripts/latest-version.sh all      # all three
```

`scripts/latest-version.sh` gets:

- Ubuntu from the official Ubuntu LTS release metadata
- pyenv from the pyenv GitHub tags
- Python from the Python versions supported by the selected pyenv release

### Build directly with Docker

The Dockerfile also accepts build arguments:

```bash
docker build \
  --build-arg UBUNTU_VERSION=26.04 \
  --build-arg PYENV_TAG=v2.9.1 \
  --build-arg PYTHON_VERSION=3.15.3 \
  -t digitalorganic/ubuntu-python:2604.3153 .
```

`build.sh` is a small wrapper around `make build`:

```bash
./build.sh
./build.sh UBUNTU_VERSION=24.04 PYTHON_VERSION=3.14.11 PYENV_VERSION=v2.9.1
```

## Tag format

The image tag is `os.python`, for example `2604.3153` = Ubuntu 26.04 + Python 3.15.3.
Override it with `TAG=...` or `IMAGE_REPO=...` when needed:

```bash
make build IMAGE_REPO=myorg/python TAG=my-custom-tag
```
