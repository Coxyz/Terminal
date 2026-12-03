# ── Humain ou agent ? ─────────────────────────────────────────────────────────
# Les surcouches de commandes (ls→eza, cat→bat/glow/lnav, grep/diff d'oh-my-zsh)
# ne servent qu'à un humain au clavier. Les agents (Claude Code, Codex, Cursor…)
# reprennent les alias et fonctions du shell : avec elles, `ls -t`, `cat`,
# `grep -r` changent de comportement ou cassent. Sans vrai terminal, ou dans un
# agent, on ne charge donc ni surcouches, ni atuin, ni la question de MAJ.
if [[ -o interactive && -t 0 && -t 1 ]] \
  && [[ -z "${CLAUDECODE}${AI_AGENT}${CODEX_SANDBOX}${CODEX_THREAD_ID}${CURSOR_AGENT}${GEMINI_CLI}" ]]; then
  _term_human=1
else
  _term_human=0
fi

# ── Oh My Zsh ────────────────────────────────────────────────────────────────
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="aussiegeek-custom"

# ── Plugins ───────────────────────────────────────────────────────────────────
# Note : zsh-syntax-highlighting doit toujours être en dernier
# Note : pas de history-substring-search — atuin gère ^R et les flèches
plugins=(
  git
  docker
  docker-compose
  npm
  node
  python
  pip
  sudo
  z
  fzf
  zsh-autosuggestions
  zsh-syntax-highlighting
)

# Complétions perso (ex. générées par `cmd completions zsh > ~/.zfunc/_cmd`) :
# ajoutées AVANT oh-my-zsh pour être prises par son unique `compinit`.
# Ne jamais rappeler `compinit` ailleurs (export.zsh…) : chaque appel coûte
# ~150-300 ms et invalide le cache de complétion.
[[ -d "$HOME/.zfunc" ]] && fpath+=("$HOME/.zfunc")

source "$ZSH/oh-my-zsh.sh"

# ── PATH ──────────────────────────────────────────────────────────────────────
# Binaires installés sans sudo (eza, fd, fzf...) : ~/.local/bin prioritaire
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
  export PATH="$HOME/.local/bin:$PATH"
fi
# -g obligatoire : `zsh-update` recharge .zshrc depuis une FONCTION, où un simple
# `typeset` créerait un `path` local VIDE (→ « command not found: rm », eza/bat/
# atuin non détectés pendant tout le rechargement).
typeset -gU path PATH

# ── Langue & format horaire ───────────────────────────────────────────────────
# LC_TIME=C.UTF-8 : format 24h neutre, disponible partout (évite l'AM/PM)
export LANG=fr_FR.UTF-8
export LC_ALL=fr_FR.UTF-8
export LC_TIME=C.UTF-8

# ── Historique ────────────────────────────────────────────────────────────────
HISTSIZE=20000
SAVEHIST=20000
setopt HIST_IGNORE_DUPS    # pas de doublons consécutifs
setopt HIST_IGNORE_SPACE   # exclure les commandes précédées d'un espace
setopt SHARE_HISTORY       # partager l'historique entre sessions

# ── Comportement ──────────────────────────────────────────────────────────────
setopt AUTO_CD             # taper un dossier = cd automatique
setopt CORRECT             # correction automatique des typos

# ── Couleur autosuggestions ───────────────────────────────────────────────────
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#666666"

# ── Éditeur ───────────────────────────────────────────────────────────────────
export EDITOR='vim'
command -v nvim >/dev/null 2>&1 && export EDITOR='nvim'

# ── Fichiers custom partagés + locaux ─────────────────────────────────────────
# Rangés dans $ZSH_CUSTOM/terminal/ et non à la racine de $ZSH_CUSTOM : oh-my-zsh
# source automatiquement tout $ZSH_CUSTOM/*.zsh, ce qui les chargeait DEUX fois
# (et dans le désordre : atuin avant export). Ici, chacun est lu une seule fois.
_term_dir="$ZSH_CUSTOM/terminal"

for _zsh_file in \
  "$_term_dir/fzf.zsh" \
  "$ZSH_CUSTOM/aliases/default.zsh" \
  "$ZSH_CUSTOM/aliases/local.zsh" \
  "$ZSH_CUSTOM/macros/default.zsh" \
  "$ZSH_CUSTOM/macros/local.zsh"; do
  [[ -f "$_zsh_file" ]] && source "$_zsh_file"
done
unset _zsh_file

# ── Overrides locaux (exports propres à la machine) ───────────────────────────
[[ -f "$_term_dir/export.zsh" ]] && source "$_term_dir/export.zsh"

# ── Atuin (après export.zsh : permet TERMINAL_DISABLE_ATUIN / ATUIN_*) ────────
# Doit rester APRÈS le chargement d'oh-my-zsh et de fzf.zsh pour que son
# bindkey ^R écrase celui du plugin fzf.
(( _term_human )) && [[ -f "$_term_dir/atuin.zsh" ]] && source "$_term_dir/atuin.zsh"

# ── Auto-update (après export.zsh pour respecter les réglages TERMINAL_*) ─────
[[ -f "$_term_dir/update.zsh" ]] && source "$_term_dir/update.zsh"
(( _term_human )) && typeset -f _term_update_check >/dev/null && _term_update_check
unset _term_dir

# ── Agents : commandes standard, sans surcouche ───────────────────────────────
if (( ! _term_human )); then
  unalias ls grep egrep fgrep 2>/dev/null
  unfunction cat diff 2>/dev/null
fi

# ── Customs ───────────────────────────────────────────────────────────────────
export VIRTUAL_ENV_DISABLE_PROMPT=1

# ── Autres ────────────────────────────────────────────────────────────────────

