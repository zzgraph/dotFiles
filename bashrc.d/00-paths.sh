#!/usr/bin/env bash

# PATH additions. Push each directory only once.
for dir in "$HOME/bin" "$HOME/.local/bin" "$HOME/.cabal/bin" "$HOME/go/bin"; do
    if [[ -d $dir && ":$PATH:" != *":$dir:"* ]]; then
        PATH="$dir:$PATH"
    fi
done
export PATH

export GOPATH="${GOPATH:-$HOME/go}"

if [[ -x "$HOME/bin/emc" ]]; then
    EDITOR="$HOME/bin/emc"
else
    EDITOR="emacsclient -a \"\""
fi
export EDITOR
export VISUAL="$EDITOR"

# Local Variables:
# mode: sh
# End:
