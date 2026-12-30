# shellcheck shell=sh
# shellcheck disable=SC1091

if [ -z "${LANG:-}" ] && [ -z "${LC_ALL:-}" ] && command -v locale >/dev/null 2>&1; then
    _locales="$(locale -a 2>/dev/null)"
    case "$_locales" in
        *C.UTF-8*|*C.utf8*) export LANG=C.UTF-8 ;;
        *en_US.UTF-8*|*en_US.utf8*) export LANG=en_US.UTF-8 ;;
        *en_GB.UTF-8*|*en_GB.utf8*) export LANG=en_GB.UTF-8 ;;
    esac
    unset _locales
fi

export HISTCONTROL="ignoreboth"
export HISTFILE="$HOME/.histfile"
export HISTFILESIZE="20000"
export HISTSIZE="10000"
export SAVEHIST="10000"
export DOCKER_BUILDKIT="1"
export BUILDX_EXPERIMENTAL="1"
export NODE_OPTIONS="--max_old_space_size=4096"
export KUBECTL_EXTERNAL_DIFF="diff --color -u -N -I generation"
export CARGO_NET_GIT_FETCH_WITH_CLI="true"
export DOTNET_WATCH_RESTART_ON_RUDE_EDIT="true"
export NPM_CONFIG_YES="true"
export NPM_CONFIG_FUND="false"
export CLR_OPENSSL_VERSION_OVERRIDE="1.1"
export BUN_CONFIG_NO_CLEAR_TERMINAL_ON_RELOAD="1"
export DO_NOT_TRACK="1"
export FORCE_COLOR="1"
export BAT_PAGING="never"
export BAT_STYLE="plain"
export BAT_TABS="2"
export DOTNET_CLI_TELEMETRY_OPTOUT="1"

export HOMEBREW_PREFIX="/home/linuxbrew/.linuxbrew"
export HOMEBREW_CELLAR="/home/linuxbrew/.linuxbrew/Cellar"
export HOMEBREW_REPOSITORY="/home/linuxbrew/.linuxbrew/Homebrew"
export PATH="/home/linuxbrew/.linuxbrew/bin:/home/linuxbrew/.linuxbrew/sbin${PATH+:$PATH}"
export MANPATH="/home/linuxbrew/.linuxbrew/share/man${MANPATH+:$MANPATH}:"
export INFOPATH="/home/linuxbrew/.linuxbrew/share/info:${INFOPATH:-}"
export BUN_INSTALL="$HOME/.bun"
export DOTNET_ROOT="$HOME/.dotnet"
export PULUMI_INSTALL="$HOME/.pulumi"

export PATH="$PATH:$PULUMI_INSTALL/bin"
export PATH="$PATH:$BUN_INSTALL/bin"
export PATH="$PATH:/home/linuxbrew/.linuxbrew/opt/ruby/bin"
export PATH="$PATH:$HOME/go/bin"
export PATH="$PATH:$HOME/.arkade/bin"
export PATH="$PATH:${KREW_ROOT:-$HOME/.krew}/bin"
export PATH="$PATH:$HOME/.cargo/bin"
export PATH="$PATH:$HOME/.kilo/bin"
export PATH="$PATH:$HOME/.dotnet"
export PATH="$PATH:$HOME/.dotnet/tools"
export PATH="$PATH:$HOME/.local/bin"
export PATH="$PATH:$HOME/bin"
export PATH="$PATH:$HOME/.pi/agent/bin"
export PATH="$PATH:$HOME/.opencode/bin"
export PATH="$PATH:/snap/bin"
export PATH="$PATH:/usr/local/sbin"
export PATH="$PATH:/usr/sbin"
export PATH="$PATH:/sbin"
