#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: list-versions.sh <ubuntu|pyenv|python> [pyenv-version]

List available versions (newest first):
  ubuntu   Ubuntu releases from the official meta-release file
  pyenv    pyenv release tags from GitHub
  python   Python versions supported by a pyenv version
           (uses the latest pyenv unless a pyenv version is given)
EOF
}

list_ubuntu() {
    curl -fsSL https://changelogs.ubuntu.com/meta-release \
        | sed -n 's/^Version: \([0-9][0-9]\.[0-9][0-9]\).*/\1/p' \
        | sort -Vr \
        | uniq
}

list_pyenv() {
    git ls-remote --tags --refs https://github.com/pyenv/pyenv.git \
        | sed 's#.*refs/tags/##' \
        | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' \
        | sort -Vr \
        | uniq
}

list_python() {
    local pyenv_version="${1:-$(./scripts/latest-version.sh pyenv)}"
    curl -fsSL "https://github.com/pyenv/pyenv/archive/refs/tags/${pyenv_version}.tar.gz" \
        | tar -tzf - \
        | sed -n 's#^[^/]*/plugins/python-build/share/python-build/\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)$#\1#p' \
        | sort -Vr \
        | awk '!seen[$0]++'
}

command="${1:-}"
case "$command" in
    ubuntu)
        list_ubuntu
        ;;
    pyenv)
        list_pyenv
        ;;
    python)
        list_python "${2:-}"
        ;;
    -h|--help|"")
        usage
        ;;
    *)
        echo "Unknown version type: ${command}" >&2
        usage >&2
        exit 1
        ;;
esac
