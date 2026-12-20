#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

ubuntu_version="$(./scripts/latest-version.sh ubuntu)"
pyenv_version="$(./scripts/latest-version.sh pyenv)"
python_version="$(./scripts/latest-version.sh python "$pyenv_version")"

printf '%s\n' "$ubuntu_version" > ubuntu-version.txt
printf '%s\n' "$pyenv_version" > pyenv-version.txt
printf '%s\n' "$python_version" > python-versions.txt

printf 'Updated versions:\n'
printf '  Ubuntu: %s\n' "$ubuntu_version"
printf '  pyenv:  %s\n' "$pyenv_version"
printf '  Python: %s\n' "$python_version"
