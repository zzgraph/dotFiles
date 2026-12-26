#!/usr/bin/env bash

#.bash_profile


if [[ ${COLORTERM:-} == gnome-* && ${TERM:-} == xterm ]] && infocmp gnome-256color >/dev/null 2>&1; then
    export TERM=gnome-256color
elif [[ ${TERM:-} == eterm-color ]] && infocmp eterm-color >/dev/null 2>&1; then
    export TERM=eterm
fi

# NVM Specific configurations https://github.com/creationix/nvm
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion


# Loading neseccery RC files from ~/.bashrc.d directory
rcDirectory="$HOME/.bashrc.d"

declare -a rcFiles=(
                    "$rcDirectory/aliases"
                    "$rcDirectory/functions"
                    "$rcDirectory/paths"
                    # "/etc/profile"
                    "$rcDirectory/npmCompletion"
                    "$rcDirectory/ngCompletion"
                    )

for rcFile in "${rcFiles[@]}"; do
    if [[ -r $rcFile ]]; then
        source "$rcFile"
    fi
done

# initializing fasd https://github.com/clvv/fasd
if command -v fasd >/dev/null 2>&1; then
    eval "$(fasd --init auto)"
fi

if [[ -r "$HOME/.dir_colors" ]] && command -v dircolors >/dev/null 2>&1; then
    eval "$(dircolors -b "$HOME/.dir_colors")"
fi

# Starship prompt (replaces the old custom prompt in ~/.bashrc.d/prompt)
if [[ $- == *i* ]] && command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
fi

# Check for interactive bash and that we haven't already been sourced.
if [ -n "${BASH_VERSION-}" -a -n "${PS1-}" -a -z "${BASH_COMPLETION_COMPAT_DIR-}" ]; then

    # Check for recent enough version of bash.
    if [ ${BASH_VERSINFO[0]} -gt 4 ] || \
       [ ${BASH_VERSINFO[0]} -eq 4 -a ${BASH_VERSINFO[1]} -ge 1 ]; then
        [ -r "${XDG_CONFIG_HOME:-$HOME/.config}/bash_completion" ] && \
            . "${XDG_CONFIG_HOME:-$HOME/.config}/bash_completion"
        if shopt -q progcomp && [ -r /usr/share/bash-completion/bash_completion ]; then
	    if [[ ( -z "$INSIDE_EMACS" || "$EMACS_BASH_COMPLETE" = "t" ) &&\
     -f /usr/share/bash-completion/bash_completion ]]; then
            # Source completion code.
		. /usr/share/bash-completion/bash_completion
	    fi
        fi
    fi

fi


unset rcFiles rcDirectory rcFile;
# less initialization script (sh)

# All less.*sh files should have the same semantics!

if [ -z "$LESSOPEN" ] && [ -x /usr/bin/lesspipe.sh ]; then
    # The '||' here is intentional, see rhbz#1254837.
    export LESSOPEN="||/usr/bin/lesspipe.sh %s"
fi
