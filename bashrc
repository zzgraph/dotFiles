# .bashrc

# Source global definitions
if [[ -r /etc/bashrc ]]; then
    . /etc/bashrc
fi

# User specific environment
if [[ ":$PATH:" != *":$HOME/.local/bin:$HOME/bin:"* ]]; then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi
export PATH

# User specific aliases, functions, and environment modules.
# Files in ~/.bashrc.d are sourced in lexical order.
if [[ -d "$HOME/.bashrc.d" ]]; then
    for rc in "$HOME/.bashrc.d"/*; do
        if [[ -f $rc ]]; then
            . "$rc"
        fi
    done
    unset rc
fi
