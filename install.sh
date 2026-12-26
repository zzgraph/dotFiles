#!/usr/bin/env bash

# Install configuration files for vim, mlterm, bash, tmux and git.
#
# Files are copied from this repository into the home directory. If a
# destination already exists with different content, it is moved to
# ~/.rcfiles.backup/ with a timestamp before the new file is installed.
# Existing files with identical content are left alone.

set -uo pipefail

for cmd in install cmp; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "This script needs the '$cmd' command from GNU coreutils." >&2
        exit 1
    fi
done

BACKUP_DIR="$HOME/.rcfiles.backup"
mkdir -p "$BACKUP_DIR"

# I use jalali calander for datetime if available
if command -v jdate >/dev/null 2>&1; then
    dateCmd=jdate
else
    dateCmd=date
fi

timestamp() {
    "$dateCmd" +%Y-%m-%d_%H:%M:%S
}

backup_target() {
    local target="$1"
    local base
    base=$(basename "$target")
    local backup="$BACKUP_DIR/$base.back.$(timestamp)"
    local n=1

    while [[ -e $backup || -L $backup ]]; do
        backup="$BACKUP_DIR/$base.back.$(timestamp).$n"
        n=$((n + 1))
    done

    mv "$target" "$backup"
    echo "Backed up $target to $backup"
}

# usage: checkInstallConfig filesVar srcSubdir destSubdir addDot makeExecutable
#
# filesVar names an array of file names in this repository. srcSubdir is
# the directory inside the repository that holds them and destSubdir is the
# directory inside $HOME to install into. With addDot=true a dot is prepended
# to every destination name. With makeExecutable=true files are installed
# with mode 775 instead of 664.
checkInstallConfig() {
    local -n filesRef="$1"
    local srcSubdir="$2"
    local destSubdir="$3"
    local addDot="$4"
    local makeExecutable="$5"
    local srcDir="$PWD${srcSubdir:+/$srcSubdir}"
    local destDir="$HOME${destSubdir:+/$destSubdir}"
    local dot=""
    local mode=664
    local file src dest

    if [[ $addDot == "true" ]]; then
        dot="."
    fi
    if [[ $makeExecutable == "true" ]]; then
        mode=775
    fi

    for file in "${filesRef[@]}"; do
        src="$srcDir/$file"
        dest="$destDir/$dot$file"

        if [[ ! -e $src ]]; then
            echo "Skipping $file: $src does not exist" >&2
            continue
        fi

        if [[ -e $dest || -L $dest ]]; then
            if [[ -f $dest && ! -L $dest ]] && cmp -s "$src" "$dest"; then
                echo "$dest is already up to date"
                continue
            fi
            backup_target "$dest"
        fi

        install -D -m "$mode" "$src" "$dest"
        echo "Installed $dest"
    done
}

# Configuration files which we should prepend their name with dot and
# install in home folder

declare -a configFiles=(
    "bashrc"
    "bash_profile"
    "vimrc"
    "dir_colors"
    "gitconfig"
    "tmux.conf"
    "gitignore_global"
)

# check if platform is Cygwin and install .minttyrc
if [[ $(uname -o 2>/dev/null) == "Cygwin" ]]; then
    configFiles+=("minttyrc")
fi

checkInstallConfig configFiles "" "" "true" "false"

declare -a binFiles=(
    "emc"
)

checkInstallConfig binFiles "bin" "bin" "false" "true"

declare -a mltermConfig=(
    "aafont"
    "color"
    "font"
    "key"
    "main"
    "taafont"
    "vaafont"
)

checkInstallConfig mltermConfig "mlterm" ".mlterm" "false" "false"

declare -a bashRcConfig=(
    "00-paths.sh"
    "05-term.sh"
    "10-aliases.sh"
    "20-functions.sh"
    "30-nvm.sh"
    "40-fasd.sh"
    "50-dircolors.sh"
    "60-bash-completion.sh"
    "75-npm-completion.sh"
    "76-ng-completion.sh"
    "80-lesspipe.sh"
    "95-starship.sh"
)

# Move modules from older layouts out of ~/.bashrc.d so they are not
# sourced twice after upgrading.
for stale in aliases functions paths ngCompletion npmCompletion prompt git-prompt; do
    staleFile="$HOME/.bashrc.d/$stale"
    if [[ -e $staleFile || -L $staleFile ]]; then
        backup_target "$staleFile"
    fi
done

checkInstallConfig bashRcConfig "bashrc.d" ".bashrc.d" "false" "false"

declare -a starshipConfig=(
    "starship.toml"
)

checkInstallConfig starshipConfig "" ".config" "false" "false"

declare -a vimBundle=(
    "commentary"
    "fugitive"
    "gruvbox"
    "happy_hacking.vim"
    "jellybeans"
    "lightline"
    "lightline-gruvbox"
    "mlterm-syntax"
    "papercolor"
    "solarized8"
    "tender-colorscheme"
    "vim-pathogen"
    "vorange"
    "wombat256"
    "zenburn"
)

if [[ ! -f $PWD/vim/bundle/vim-pathogen/autoload/pathogen.vim ]]; then
    echo "Vim submodules are not initialized. Run: git submodule update --init --recursive" >&2
fi

shopt -s nullglob

for vim in "${vimBundle[@]}"; do
    for subdir in plugin doc colors autoload test; do
        bundleDir="$PWD/vim/bundle/$vim/$subdir"
        [[ -d $bundleDir ]] || continue

        bundleFiles=()
        for path in "$bundleDir"/*; do
            [[ -f $path ]] || continue
            bundleFiles+=("$(basename "$path")")
        done

        if (( ${#bundleFiles[@]} > 0 )); then
            checkInstallConfig bundleFiles "vim/bundle/$vim/$subdir" ".vim/bundle/$vim/$subdir" "false" "false"
        fi
    done
done

shopt -u nullglob

exit 0
