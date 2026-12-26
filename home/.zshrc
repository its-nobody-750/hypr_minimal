export EDITOR=nvim
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# History
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt append_history share_history hist_ignore_dups auto_cd

# Completion
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# Keys: up/down search history by what is already typed
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# Double Esc: put sudo in front of the command
sudo-line() { [[ $BUFFER == sudo\ * ]] && BUFFER="${BUFFER#sudo }" || BUFFER="sudo $BUFFER"; CURSOR=$#BUFFER; }
zle -N sudo-line
bindkey '\e\e' sudo-line

# Aliases
alias ..='cd ..'
alias c='clear'
alias ff='fastfetch'
alias nf='fastfetch'
alias pf='fastfetch'
alias ls='eza -a --icons=always'
alias ll='eza -al --icons=always'
alias lt='eza -a --tree --level=1 --icons=always'
alias v='$EDITOR'
alias vim='$EDITOR'
alias wifi='nmtui'
alias lock='hyprlock'
alias system='btop'
alias filemanager='thunar'
alias updates='sudo pacman -Syu'
alias shutdown='systemctl poweroff'
alias screenshot='~/.config/hypr/scripts/screenshot.sh'
alias wallpaper='~/.config/hypr/scripts/wallpaper.sh'

# Git
alias gs='git status'
alias ga='git add'
alias gc='git commit -m'
alias gp='git push'
alias gpl='git pull'
alias gst='git stash'
alias gsp='git stash; git pull'
alias gfo='git fetch origin'
alias gcheck='git checkout'

# Machine-specific additions, not tracked
[ -f ~/.zshrc_custom ] && source ~/.zshrc_custom

# Ctrl+R history search, prompt, plugins (syntax highlighting goes last)
source <(fzf --zsh)
[ "$TERM" != linux ] && eval "$(starship init zsh)"
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
