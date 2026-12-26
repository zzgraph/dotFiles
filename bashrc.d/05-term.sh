#!/usr/bin/env bash

# Use a 256-color TERM for GNOME terminals when available.
if [[ ${COLORTERM:-} == gnome-* && ${TERM:-} == xterm ]] && infocmp gnome-256color >/dev/null 2>&1; then
    export TERM=gnome-256color
elif [[ ${TERM:-} == eterm-color ]] && infocmp eterm-color >/dev/null 2>&1; then
    export TERM=eterm
fi
