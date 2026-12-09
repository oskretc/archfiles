# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$HOME/.local/go/bin:$HOME/node_modules/.bin:$HOME/go/bin:$HOME/.cargo/bin:$PATH
export PATH=$PATH:/usr/local/go/bin

ZINIT_HOME="${HOME}/.local/share/zinit/zinit.git"
if [ ! -d "$ZINIT_HOME" ]; then
  mkdir -p "$(dirname $ZINIT_HOME)"
  git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
source "${ZINIT_HOME}/zinit.zsh"
zinit ice depth=1; zinit light romkatv/powerlevel10k

autoload -Uz compinit
compinit
# zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit light Aloxaf/fzf-tab
# zinit light yetone/smart-suggestion

zinit snippet OMZP::git
zinit snippet OMZP::sudo
zinit snippet OMZP::archlinux
zinit ice as"program" from"gh-r" pick"zsh-patina-*/zsh-patina" atload'eval "$(zsh-patina activate)" && eval "$(zsh-patina completion)"'
zinit light michel-kraemer/zsh-patina

# if you _only_ want to install the shell-plugin, do this; otherwise look above for a "everything via zinit" solution
zinit load atuinsh/atuin


# Lines configured by zsh-newuser-install

HISTFILE=~/.histfile
HISTSIZE=5000
SAVEHIST=5000
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

setopt autocd
unsetopt beep
bindkey -e
# End of lines configured by zsh-newuser-install
# The following lines were added by compinstall
zstyle :compinstall filename "${HOME}/.zshrc"
zstyle ':completion:*' menu no
zstyle ":fzf-tab:complete:cd:*" fzf-preview 'ls --color $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

zinit cdreplay -q
# End of lines added by compinstall
eval "$(fzf --zsh)"
eval "$(zoxide init --cmd cd zsh)"
# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# User configuration

function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}
function source_if_exists () {
    if test -r "$1"; then
        source "$1"
    fi
}
function dre() {
	echo "Recreating dco service" $1
	if [ "$1" != "" ]
	then
		docker compose pull $1
		docker compose stop $1
		docker compose rm -f $1
		docker compose up -d $1
		docker compose logs -f --tail=50 $1
		
	else 
		echo "empty argument, please specify docker image"
	fi #if close
}
source_if_exists ~/aliases.zsh



# fzf config
 
export FZF_DEFAULT_OPTS=$FZF_DEFAULT_OPTS'
  --multi
  --color=fg:-1,fg+:#d0d0d0,bg:-1,bg+:#262626
  --color=hl:#5f87af,hl+:#5fd7ff,info:#afaf87,marker:#87ff00
  --color=prompt:#d63d00,spinner:#af5fff,pointer:#af5fff,header:#87afaf
  --color=border:#262626,label:#aeaeae,query:#d9d9d9
  --border="rounded" --border-label="" --preview-window="border-rounded" --prompt="> "
  --marker=">" --pointer="◆" --separator="─" --scrollbar="│"
  --info="right"'
export FZF_DEFAULT_COMMAND="fd --hidden --strip-cwd-prefix --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type=d --hidden --strip-cwd-prefix --exclude .git"
# Use fd (https://github.com/sharkdp/fd) for listing path candidates.
# - The first argument to the function ($1) is the base path to start traversal
# - See the source code (completion.{bash,zsh}) for the details.
_fzf_compgen_path() {
  fd --hidden --exclude .git . "$1"
}
# Use fd to generate the list for directory completion
_fzf_compgen_dir() {
  fd --type=d --hidden --exclude .git . "$1"
}
# fzf git-delta eza and bat all toghether
show_file_or_dir_preview="if [ -d {} ]; then eza --tree --color=always {} | head -200; else bat -n --color=always --line-range :500 {}; fi"
export FZF_CTRL_T_OPTS="--preview '$show_file_or_dir_preview'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always {} | head -200'"
# Advanced customization of fzf options via _fzf_comprun function
# - The first argument to the function is the name of the command.
# - You should make sure to pass the rest of the arguments to fzf.
_fzf_comprun() {
  local command=$1
  shift

  case "$command" in
    cd)           fzf --preview 'eza --tree --color=always {} | head -200' "$@" ;;
    export|unset) fzf --preview "eval 'echo ${}'"         "$@" ;;
    ssh)          fzf --preview 'dig {}'                   "$@" ;;
    *)            fzf --preview "$show_file_or_dir_preview" "$@" ;;
  esac
}
fzf_helix() {
    local file
    # Run fd and fzf, capturing the output
    file=$(fd --hidden --strip-cwd-prefix --exclude .git | fzf --preview 'if [ -d {} ]; then eza --tree --color=always {} | head -200; else bat -n --color=always --line-range :500 {}; fi')

    # Only open helix if a file was actually selected (variable is not empty)
    if [[ -n "$file" ]]; then
        ms "$file"
    fi
}
fzf_second() {
    local file
    cd ~/secondbrain
    # Run fd and fzf, capturing the output
    file=$(fd --type file -e md --hidden --strip-cwd-prefix --exclude .git | fzf --preview 'if [ -d {} ]; then eza --tree --color=always {} | head -200; else bat -n --color=always --line-range :500 {}; fi')

    # Only open helix if a file was actually selected (variable is not empty)
    if [[ -n "$file" ]]; then
        mdd "$file"
    fi
}
# eval "$(atuin init zsh)"
# zoxide, better cd
eval "$(zoxide init zsh)"
# eval "$(niri completions zsh)"
if (($+commands[niri] )); then
	source <(niri completions zsh)
fi
# if (($+commands[noctalia] )); then
# 	source <(noctalia completions zsh)
# fi
# eval "$(zellij setup --generate-completion zsh)"
zellij_toggle() {
	za
}
zle -N zellij_toggle_widget zellij_toggle

bindkey "^j" zellij_toggle_widget

# this enables to edit command buffer in editor
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^e^e' edit-command-line


# source ~/.zsh-ai-cmd/zsh-ai-cmd.plugin.zsh
export EDITOR='ms'
GPG_TTY=$(tty)
export GPG_TTY

source_if_exists ~/.cargo/env

# IntelliShell
export INTELLI_HOME="/home/osto/.local/share/intelli-shell"
# export INTELLI_SEARCH_HOTKEY='^@'
# export INTELLI_VARIABLE_HOTKEY='^l'
# export INTELLI_BOOKMARK_HOTKEY='^b'
# export INTELLI_FIX_HOTKEY='^x'
# export INTELLI_SKIP_ESC_BIND=0
# alias is="intelli-shell"
export PATH="$INTELLI_HOME/bin:$PATH"
eval "$(intelli-shell init zsh)"
eval "$(gopass completion zsh)"

if (($+commands[jk] )); then
	source <(jk completion zsh)
fi
# pnpm                                                                                   
export PNPM_HOME="/home/oscar/.local/share/pnpm"                                         
case ":$PATH:" in                                                                        
  *":$PNPM_HOME:"*) ;;                                                                   
  *) export PATH="$PNPM_HOME:$PATH" ;;                                                   
esac                                                                                     
# pnpm end                                                                               
                                                                                         
export NVM_DIR="$HOME/.nvm"                                                              
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm                       
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion 



# Added by Antigravity CLI installer
export PATH="/home/osto/.local/bin:$PATH"

# Keep last: it aliases `main` to its own keymap, so anything binding keys after it (e.g. intelli-shell binds Esc) overrides the plugin.
# helix-style modal editing (colemak-dh fork), cloned from github.com/oskretc/zsh-helix-mode
if [[ ! -d ~/.zsh-helix-mode ]]; then
	git clone git@github.com:oskretc/zsh-helix-mode.git ~/.zsh-helix-mode
fi
source_if_exists ~/.zsh-helix-mode/zsh-helix-mode.plugin.zsh

# zsh-helix-mode compatibility with zinit plugins loaded above
ZSH_AUTOSUGGEST_CLEAR_WIDGETS+=(
	zhm_history_prev
	zhm_history_next
	zhm_prompt_accept
	zhm_accept
	zhm_accept_or_insert_newline
)
ZSH_AUTOSUGGEST_ACCEPT_WIDGETS+=(
	zhm_move_right
	zhm_clear_selection_move_right
)
ZSH_AUTOSUGGEST_PARTIAL_ACCEPT_WIDGETS+=(
	zhm_move_next_word_start
	zhm_move_next_word_end
)
zhm-add-update-region-highlight-hook
zhm_wrap_widget fzf-tab-complete zhm_fzf_tab_complete
bindkey '^I' zhm_fzf_tab_complete

# the plugin uses its own keymaps, so rebind edit-command-line (Ctrl+e twice) for them
zhm_wrap_widget edit-command-line zhm_edit_command_line
bindkey -M hxins '^e^e' zhm_edit_command_line
bindkey -M hxnor '^e^e' zhm_edit_command_line

# same for the zellij toggle (overrides the plugin's Ctrl+j accept; Enter still accepts)
bindkey -M hxins '^j' zellij_toggle_widget
bindkey -M hxnor '^j' zellij_toggle_widget

# intelli-shell hotkeys (Ctrl+space search, Ctrl+b save, Ctrl+l variable, Ctrl+x fix) for the plugin's keymaps
for w in search save variable fix; do
	zhm_wrap_widget _intelli_$w zhm_intelli_$w
done
for m in hxins hxnor; do
	bindkey -M $m '^@' zhm_intelli_search
	bindkey -M $m '^b' zhm_intelli_save
	bindkey -M $m '^l' zhm_intelli_variable
	bindkey -M $m '^x' zhm_intelli_fix
done

# bun completions
[ -s "/home/osto/.bun/_bun" ] && source "/home/osto/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# LifeOS launch command (loads the LifeOS system prompt)
alias lifeos='bun "/home/osto/.claude/LIFEOS/TOOLS/lifeos.ts" -s "/home/osto/.claude/LIFEOS/LIFEOS_SYSTEM_PROMPT.md"'
