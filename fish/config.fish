if status is-interactive
    # Commands to run in interactive sessions can go here
    mise activate fish | source
    starship init fish | source

    type -q step; and step completion fish | source
    type -q docker; and docker completion fish | source
    type -q pueue; and pueue completions fish | source

    fish_vi_key_bindings

    set -g fish_escape_delay_ms 10

    alias ls "eza -la"
    alias gs="git status"
    alias gl="git lg"
    alias gd="git diff"
    alias gw="./gradlew"
    alias img="chafa -f kitty --passthrough tmux"

    source "$__fish_config_dir/completions/gradlew.fish"
    set -g fish_color_autosuggestion brblack
end


# Starship shell prompt

# Rust build cache
if type -q sccache
    set -gx RUSTC_WRAPPER (command -v sccache)
end
set -gx SCCACHE_CACHE_SIZE 20G

set -gx CARGO_PROFILE_DEV_DEBUG false
set -gx CARGO_PROFILE_DEV_STRIP true

set -gx EDITOR nvim
set -gx PAGER "bat --wrap never --plain"


# PostgreSQL
set -gx PSQL_PAGER "bat --wrap never --plain"


# Paths
fish_add_path $HOME/go/bin
fish_add_path $HOME/.local/bin
fish_add_path "$HOME/.cargo/bin"
fish_add_path --move /opt/homebrew/bin /opt/homebrew/sbin
if test -f "$HOME/export-esp.sh"
    source "$HOME/export-esp.sh"
end


# Cargo cross automation
function crossmac
    env TMPDIR="$HOME/.cache/rust-cross-compiler" cargo cross build \
        --target aarch64-unknown-linux-gnu \
        --glibc-version 2.34 \
        $argv
end

function crosslinux
    env TMPDIR="$HOME/.cache/rust-cross-compiler" cargo cross build \
        --target x86_64-unknown-linux-gnu \
        --glibc-version 2.34 \
        $argv
end

function nvimchanges
    git diff --name-only --relative --diff-filter=ACMR -z | xargs -0 nvim --
end

function pg --description "Connect to the current environment's database"
    if not set -q DATABASE_URL; or test -z "$DATABASE_URL"
        echo "DATABASE_URL is not set" >&2
        return 1
    end

    psql "$DATABASE_URL" $argv
end

# fzf
set -gx FZF_DEFAULT_COMMAND \
    "fd --type f --strip-cwd-prefix --exclude .git --exclude node_modules --exclude Library --exclude go --exclude venv/"


# Android
switch (uname)
    case Darwin
        set -gx ANDROID_HOME "$HOME/Library/Android/sdk"
    case Linux
        set -gx ANDROID_HOME "$HOME/Android/Sdk"
end

fish_add_path $ANDROID_HOME/platform-tools
fish_add_path $ANDROID_HOME/emulator
fish_add_path $ANDROID_HOME/cmdline-tools/latest/bin


# PostgreSQL tools
fish_add_path /opt/homebrew/opt/libpq/bin
