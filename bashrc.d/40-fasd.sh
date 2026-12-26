#!/usr/bin/env bash

# Initialize fasd https://github.com/clvv/fasd when it is installed.
if command -v fasd >/dev/null 2>&1; then
    eval "$(fasd --init auto)"
fi
