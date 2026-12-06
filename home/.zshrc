export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(git
    sudo                           # ESC ESC adiciona sudo ao comando
    extract                        # `extract arquivo.zip/tar/rar...`
    zsh-autosuggestions
    zsh-syntax-highlighting
)
fpath+=$ZSH/custom/plugins/zsh-completions/src

# ---- Histórico ----
HISTSIZE=100000
SAVEHIST=100000
setopt HIST_IGNORE_ALL_DUPS HIST_REDUCE_BLANKS HIST_FIND_NO_DUPS INC_APPEND_HISTORY

# ---- Sugestões (texto cinza ao digitar; → aceita, Ctrl+→ aceita uma palavra) ----
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=30

# ---- Lista do histórico aparecendo AO VIVO enquanto digita ----
# (precisa vir antes do oh-my-zsh, que chama compinit)
zstyle ':autocomplete:*' default-context history-incremental-search-backward
zstyle ':autocomplete:history-incremental-search-backward:*' list-lines 15
zstyle ':autocomplete:*' min-input 1
source $ZSH/custom/plugins/zsh-autocomplete/zsh-autocomplete.plugin.zsh

source $ZSH/oh-my-zsh.sh

# o oh-my-zsh sobrescreve as setas do zsh-autocomplete; religa aqui
# ↓ entra na lista do histórico, ↑ abre o histórico completo
bindkey '^[[B' down-line-or-select '^[OB' down-line-or-select
bindkey '^[[A' up-line-or-search   '^[OA' up-line-or-search
bindkey '^[[1;5C' forward-word     # Ctrl+→
bindkey '^[[1;5D' backward-word    # Ctrl+←

# Tab = completar arquivos/comandos de verdade. O Tab do zsh-autocomplete reaproveita
# a lista ao vivo, que aqui é de histórico, e não completa caminhos novos.
zle -C tab-complete complete-word _main_complete
bindkey '^I' tab-complete

# ---- Completação sem diferenciar maiúsculas ----
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
zstyle ':completion:*' group-name ''

# ---- Ferramentas (carregam só se instaladas: sudo pacman -S fzf zoxide bat) ----
if (( $+commands[fzf] )); then
  source <(fzf --zsh)              # Ctrl+R histórico fuzzy, Ctrl+T arquivos, Alt+C pastas
  export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border --info=inline'
  (( $+commands[fd] )) && export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git' FZF_CTRL_T_COMMAND='fd --type f --hidden --exclude .git'
fi
(( $+commands[zoxide] )) && eval "$(zoxide init zsh --cmd cd)"   # `cd proj` pula p/ pasta mais usada
(( $+commands[bat] )) && alias cat='bat --paging=never --style=plain'

# eza no lugar do ls
alias ls='eza --icons --group-directories-first'
alias ll='eza -l --icons --git --group-directories-first'
alias la='eza -la --icons --git --group-directories-first'
alias lt='eza --tree --level=2 --icons'
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Comandos (cd, ls, git...) em negrito na cor mais clara da paleta do pywal (cores 1-6),
# para destacar em qualquer wallpaper.
() {
  local best=7 i hex; local -i lum max=0
  for i in 1 2 3 4 5 6; do
    hex=$(grep -m1 "^color$i=" ~/.cache/wal/colors.sh 2>/dev/null | cut -d"'" -f2); hex=${hex#\#}
    [[ $hex =~ ^[0-9A-Fa-f]{6}$ ]] || continue
    lum=$(( (299*16#${hex[1,2]} + 587*16#${hex[3,4]} + 114*16#${hex[5,6]}) / 1000 ))
    (( lum > max )) && { max=lum; best=$i; }
  done
  (( max < 110 )) && best=15
  typeset -gA ZSH_HIGHLIGHT_STYLES
  local t
  for t in builtin command alias suffix-alias global-alias function precommand hashed-command reserved-word; do
    ZSH_HIGHLIGHT_STYLES[$t]="fg=$best,bold"
  done
}
(( $+commands[ng] )) && source <(ng completion script)

fastfetch

export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.config/composer/vendor/bin:$PATH"
