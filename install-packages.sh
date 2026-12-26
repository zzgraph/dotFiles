#!/usr/bin/env bash

# Install the Fedora packages required by this dotfiles repository.
# Usage: bash install-packages.sh [packages-file]

set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
PACKAGE_FILE="${1:-$SCRIPT_DIR/packages.txt}"

if ! command -v dnf >/dev/null 2>&1; then
    echo "This script requires dnf (Fedora Linux)." >&2
    exit 1
fi

if [[ ! -r $PACKAGE_FILE ]]; then
    echo "Cannot read package list: $PACKAGE_FILE" >&2
    exit 1
fi

mapfile -t packages < <(
    sed -e 's/#.*//' -e 's/[[:space:]]//g' "$PACKAGE_FILE" | grep -v '^$'
)

if (( ${#packages[@]} == 0 )); then
    echo "No packages listed in $PACKAGE_FILE" >&2
    exit 1
fi

echo "Installing packages: ${packages[*]}"
if [[ $EUID -eq 0 ]]; then
    dnf install -y "${packages[@]}"
else
    sudo dnf install -y "${packages[@]}"
fi
