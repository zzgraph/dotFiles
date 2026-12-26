#!/usr/bin/env bash

# Load LS_COLORS color definitions for ls and friends.
if [[ -r "$HOME/.dir_colors" ]] && command -v dircolors >/dev/null 2>&1; then
    eval "$(dircolors -b "$HOME/.dir_colors")"
fi
