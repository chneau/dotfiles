. ~/.profile

case $- in
*i*) ;;      # this shell is interactive
*) return ;; # this shell is not interactive, early return
esac

setopt extendedglob
setopt dotglob
setopt globstarshort
setopt cdablevars
setopt AUTO_CD
setopt SHARE_HISTORY
setopt EXTENDED_HISTORY
setopt HIST_IGNORE_SPACE
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_REDUCE_BLANKS
setopt INTERACTIVE_COMMENTS
setopt NO_CASE_GLOB
setopt PUSHD_IGNORE_DUPS
setopt AUTO_PUSHD
setopt RM_STAR_WAIT
setopt COMPLETE_IN_WORD
setopt ALWAYS_TO_END
setopt PROMPT_SUBST
setopt AUTO_MENU
unsetopt MENU_COMPLETE


zmodload zsh/datetime
autoload -U colors && colors
TMOUT=1
TRAPALRM() {
    [ "$WIDGET" != "expand-or-complete" ] \
    && [ "$WIDGET" != "fzf-history-widget" ] \
    && [ "$WIDGET" != "fzf-file-widget" ] \
    && [ "$WIDGET" != "fzf-cd-widget" ] \
    && [ "$WIDGET" != "fzf-tab-complete" ] \
    && [ "$WIDGET" != "fzf-completion" ] \
    && [ -z "$POSTDISPLAY" ] \
    && zle reset-prompt
}
preexec() {
    timer=$EPOCHREALTIME
}
precmd() {
    Last_Command=$? # Must come first!
    if [[ -n "$timer" ]]; then
        integer elapsed=$(( (EPOCHREALTIME - timer) * 1000000 ))
        us=$((elapsed % 1000))
        ms=$(((elapsed / 1000) % 1000))
        s=$(((elapsed / 1000000) % 60))
        m=$(((elapsed / 60000000) % 60))
        h=$((elapsed / 3600000000))
        if ((h > 0)); then
            timer_show=${h}h${m}m
        elif ((m > 0)); then
            timer_show=${m}m${s}s
        elif ((s >= 10)); then
            timer_show=${s}.$((ms / 100))s
        elif ((s > 0)); then
            timer_show=${s}.$(printf %03d $ms)s
        elif ((ms >= 100)); then
            timer_show=${ms}ms
        elif ((ms > 0)); then
            timer_show=${ms}.$((us / 100))ms
        else
            timer_show=${us}us
        fi

        if [[ $Last_Command == 0 ]]; then
            RPROMPT="%B%F{green}${timer_show}%f%b"
        else
            local err_msg
            if (( $+functions[nice_exit_code] )); then
                err_msg="$(nice_exit_code ${Last_Command}) "
            else
                err_msg="${Last_Command} "
            fi
            RPROMPT="%B%F{red}${err_msg}${timer_show}%f%b"
        fi
        unset timer
    else
        RPROMPT=
    fi
}

PROMPT="%B%F{green}%D{%H:%M:%S} %n@%m %F{blue}%~ $ %f%b"

. $HOME/.aliases

bindkey -e
bindkey "^R" history-incremental-search-backward  # ctrl-r
bindkey "^[[A" history-beginning-search-backward  # up arrow
bindkey "^[[B" history-beginning-search-forward   # down arrow
bindkey "^[[5~" history-beginning-search-backward # page up
bindkey "^[[6~" history-beginning-search-forward  # page down
bindkey "^[[1;5C" forward-word                    # ctrl-right
bindkey "^[[1;5D" backward-word                   # ctrl-left
bindkey "^[[H" beginning-of-line                  # home
bindkey "^[[F" end-of-line                        # end
bindkey "^[[3~" delete-char                       # delete

alias cat='bat'
alias ls='eza --icons=auto'
alias l='eza -F auto --icons=auto'
alias ll='eza -alhF auto --icons=auto'
alias lld='eza -alhF auto --icons=auto --sort date --group-directories-first'
alias kubectl='kubecolor'
export BAT_THEME='Catppuccin Mocha'

### Added by Zinit's installer
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
[ ! -d $ZINIT_HOME ] && mkdir -p "$(dirname $ZINIT_HOME)"
[ ! -d $ZINIT_HOME/.git ] && git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
source "${ZINIT_HOME}/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit
### End of Zinit's installer chunk

# Add custom completions directory to fpath
mkdir -p "${ZSH_CACHE_DIR:-$HOME/.cache/zsh}/completions"
fpath=("${ZSH_CACHE_DIR:-$HOME/.cache/zsh}/completions" $fpath)

# Initialize completions before loading completion-dependent plugins (24h cache)
autoload -Uz compinit
typeset -g _comp_dumpfile="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
mkdir -p "$(dirname "$_comp_dumpfile")"
if [[ -n "$_comp_dumpfile"(#qN.mh+24) || ! -s "$_comp_dumpfile" ]]; then
    compinit -d "$_comp_dumpfile" -i
else
    compinit -C -d "$_comp_dumpfile"
fi
unset zle_bracketed_paste

# Cached kubectl completion
if (( $+commands[kubectl] )); then
    _k8s_comp_cache="${ZSH_CACHE_DIR:-$HOME/.cache/zsh}/completions/_kubectl"
    if [[ ! -f "$_k8s_comp_cache" ]] || [[ "$_k8s_comp_cache" -ot "$(whence -p kubectl)" ]]; then
        command kubectl completion zsh > "$_k8s_comp_cache" 2>/dev/null
    fi
    [[ -f "$_k8s_comp_cache" ]] && source "$_k8s_comp_cache"
    compdef kubecolor=kubectl
fi

# FZF environment options & preview defaults
export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border --inline-info"
export FZF_DEFAULT_COMMAND="fd --type f --hidden --follow --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type d --hidden --follow --exclude .git"
export _ZO_FZF_OPTS='--height=60% --border'

zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors 'di=34:ln=35:so=32:pi=33:ex=31:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=34;42:st=37;44'
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
zstyle ':fzf-tab:complete:cat:*' fzf-preview 'bat --color=always --style=plain $realpath'
zstyle ':fzf-tab:complete:kill:*' fzf-preview 'ps -p $word -o pid,comm,args'
zstyle ':fzf-tab:complete:git-checkout:*' fzf-preview 'git log -1 --oneline --decorate $word 2>/dev/null'
zstyle ':fzf-tab:complete:git-switch:*' fzf-preview 'git log -1 --oneline --decorate $word 2>/dev/null'
zstyle ':fzf-tab:*' fzf-flags --height=60% --border --bind=tab:accept

# Exit code styling for bric3/nice-exit-code
export ZSH_PROMPT_EXIT_SIGNAL_PREFIX=""
export ZSH_PROMPT_EXIT_SIGNAL_SUFFIX=""

if (( $+commands[fzf] )); then
    source <(fzf --zsh)
    bindkey '^I' expand-or-complete
fi

ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#6c707e'
ZSH_AUTOSUGGEST_MANUAL_REBIND=1

forgit_add=fga
forgit_checkout_commit=fgco
forgit_diff=fgd
forgit_rebase=fgrb
forgit_stash_push=fgsp
forgit_switch_branch=fgsw

zinit wait light-mode lucid for \
    if'[[ -z $commands[bat] ]]' from"gh-r" as"command" mv"bat*/bat -> bat" pick"bat" @sharkdp/bat \
    if'[[ -z $commands[eza] ]]' from"gh-r" as"command" pick"eza" @eza-community/eza \
    if'[[ -z $commands[fd] ]]' from"gh-r" as"command" mv"fd*/fd -> fd" pick"fd" @sharkdp/fd \
    if'[[ -z $commands[fzf] ]]' from"gh-r" as"command" pick"fzf" atload'if command fzf --version >/dev/null 2>&1; then source <(command fzf --zsh); bindkey "^I" expand-or-complete; fi' @junegunn/fzf \
    if'[[ -z $commands[kubecolor] ]]' from"gh-r" as"command" pick"kubecolor" atload'(( $+commands[kubectl] )) && compdef kubecolor=kubectl 2>/dev/null' @kubecolor/kubecolor \
    if'[[ -z $commands[rg] ]]' from"gh-r" as"command" mv"ripgrep*/rg -> rg" pick"rg" @BurntSushi/ripgrep \
    if'command fzf --version >/dev/null 2>&1' depth"1" @Aloxaf/fzf-tab \
    depth"1" @wfxr/forgit \
    depth"1" @bric3/nice-exit-code \
    depth"1" @hlissner/zsh-autopair \
    depth"1" @MichaelAquilina/zsh-you-should-use \
    depth"1" @micrenda/zsh-nohup \
    depth"1" atclone"sed -i 's/\"\$open\" \"\$openurl\"/\$open \"\$openurl\"/' git-open" atpull"%atclone" @paulirish/git-open \
    depth"1" @zdharma-continuum/fast-syntax-highlighting \
    depth"1" atload'bindkey "^[^M" autosuggest-execute; _zsh_autosuggest_start;' @zsh-users/zsh-autosuggestions \
    blockf depth"1" atpull'zinit creinstall -q .' atload'zicdreplay' @zsh-users/zsh-completions \
    @OMZL::functions.zsh \
    @OMZP::colored-man-pages \
    @OMZP::fancy-ctrl-z \
    @OMZP::sudo

if (( $+commands[zoxide] )); then
    eval "$(zoxide init zsh --cmd j)"
fi