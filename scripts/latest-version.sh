#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: latest-version.sh <ubuntu|pyenv|python|all> [pyenv-version]

Print the latest version for:
  ubuntu   latest Ubuntu LTS version (e.g. 26.04)
  pyenv    latest pyenv release tag (e.g. v2.9.1)
  python   latest stable CPython supported by pyenv
           (uses the latest pyenv unless a pyenv version is given)
  all      show ubuntu, pyenv, and python versions
EOF
}

latest_ubuntu() {
    local version
    version="$(
        curl -fsSL https://changelogs.ubuntu.com/meta-release-lts \
            | sed -n 's/^Version: \([0-9][0-9]\.[0-9][0-9]\).*/\1/p' \
            | sort -V \
            | tail -n 1
    )"
    [[ -n "$version" ]] || { echo "Could not determine latest Ubuntu version" >&2; return 1; }
    printf '%s\n' "$version"
}

latest_pyenv() {
    local version
    version="$(
        git ls-remote --tags --refs https://github.com/pyenv/pyenv.git \
            | sed 's#.*refs/tags/##' \
            | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' \
            | sort -V \
            | tail -n 1
    )"
    [[ -n "$version" ]] || { echo "Could not determine latest pyenv version" >&2; return 1; }
    printf '%s\n' "$version"
}

latest_python() {
    local pyenv_version="${1:-$(latest_pyenv)}"
    local version
    version="$(
        curl -fsSL "https://github.com/pyenv/pyenv/archive/refs/tags/${pyenv_version}.tar.gz" \
            | tar -tzf - \
            | sed -n 's#^[^/]*/plugins/python-build/share/python-build/\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)$#\1#p' \
            | sort -V \
            | tail -n 1
    )"
    [[ -n "$version" ]] || { echo "Could not determine latest Python version for pyenv ${pyenv_version}" >&2; return 1; }
    printf '%s\n' "$version"
}

command="${1:-}"
case "$command" in
    ubuntu)
        latest_ubuntu
        ;;
    pyenv)
        latest_pyenv
        ;;
    python)
        latest_python "${2:-}"
        ;;
    all)
        pyenv_version="$(latest_pyenv)"
        printf 'ubuntu=%s\n' "$(latest_ubuntu)"
        printf 'pyenv=%s\n' "$pyenv_version"
        printf 'python=%s\n' "$(latest_python "$pyenv_version")"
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
