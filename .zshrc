# .zshrc
#
# Packages needed on a new machine:
#   Fedora: sudo dnf install zsh zsh-autosuggestions zsh-syntax-highlighting fzf zoxide git
#   Debian/Ubuntu: sudo apt install zsh zsh-autosuggestions zsh-syntax-highlighting fzf zoxide git
# Then make zsh the default shell and log out/in:
#   chsh -s "$(which zsh)"
# Font with the ❯ symbol: JetBrains Mono (or any Nerd Font)

# ---- PATH (same as .bashrc) ----
typeset -U path            # no duplicate PATH entries
path=("$HOME/.local/bin" "$HOME/bin" $path)
export PATH

# ---- History ----
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS

# ---- General ----
setopt AUTO_CD             # type a directory name to cd into it
setopt INTERACTIVE_COMMENTS
setopt NO_BEEP

# ---- Completion ----
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select                          # arrow-key menu on Tab
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'      # case-insensitive
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"     # colored file list
setopt COMPLETE_IN_WORD

# ---- Key bindings (emacs-style, like bash) ----
bindkey -e
bindkey '^[[H'    beginning-of-line     # Home
bindkey '^[[F'    end-of-line           # End
bindkey '^[[3~'   delete-char           # Delete
bindkey '^[[1;5C' forward-word          # Ctrl+Right
bindkey '^[[1;5D' backward-word         # Ctrl+Left
bindkey '^[[Z'    reverse-menu-complete # Shift+Tab
# Up/Down search history by what you've already typed
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search

# ---- Prompt: user@host dir (branch) % ----
# Branch is shown only when it's not main/master
autoload -Uz vcs_info
zstyle ':vcs_info:git:*' formats '%b'
precmd() {
  vcs_info
  case $vcs_info_msg_0_ in
    ''|main|master) git_branch='' ;;
    *) git_branch=" %F{yellow}(${vcs_info_msg_0_})%f" ;;
  esac
}
setopt PROMPT_SUBST
PROMPT='%F{green}%n@%m%f %F{blue}%1~%f${git_branch} %(!.#.❯) '

# ---- Shared aliases (same file bash uses) ----
[ -f ~/.config/shell/aliases ] && source ~/.config/shell/aliases

# ---- fzf: Ctrl+R fuzzy history, Ctrl+T fuzzy file picker, Alt+C fuzzy cd ----
if command -v fzf >/dev/null; then
  source <(fzf --zsh)
fi

# ---- zoxide: "z doc" jumps to your most-used matching folder, "zi" picks with fzf ----
if command -v zoxide >/dev/null; then
  eval "$(zoxide init zsh)"
fi

# ---- Esc Esc: put sudo in front of the current (or last) command ----
sudo-command-line() {
  [[ -z $BUFFER ]] && LBUFFER="$(fc -ln -1)"
  if [[ $BUFFER == sudo\ * ]]; then
    LBUFFER="${LBUFFER#sudo }"
  else
    LBUFFER="sudo $LBUFFER"
  fi
}
zle -N sudo-command-line
bindkey '\e\e' sudo-command-line

# ---- Plugins (keep syntax-highlighting last) ----
source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
bindkey '^ ' autosuggest-accept   # Ctrl+Space accepts suggestion (→ also works)
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
