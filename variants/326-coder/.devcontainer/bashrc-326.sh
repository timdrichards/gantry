# COMPSCI 326 shell defaults (sourced from /etc/bash.bashrc).
# The same commands as the gantry dev container, minus Docker.

__git_branch() { git rev-parse --abbrev-ref HEAD 2>/dev/null | sed 's/.*/ (\0)/'; }
PS1='\[\e[0;36m\]\u\[\e[0m\]@\[\e[0;33m\]coder\[\e[0m\]:\[\e[0;34m\]\w\[\e[0;35m\]$(__git_branch)\[\e[0m\]\n\$ '

export EDITOR=nano VISUAL=nano
export NODE_ENV=development FORCE_COLOR=1
export HISTSIZE=10000 HISTFILESIZE=20000 HISTCONTROL=ignoredups:erasedups
shopt -s histappend
export PATH="$HOME/.local/bin:$PATH"

# MongoDB. `dc-up mongo`, `dc-down` and `mongo-dev` are the gantry names
# students already use; here they run MongoDB inside this workspace.
dc-up() {
  case "${1:-mongo}" in
    mongo|mongodb) 326-db start ;;
    *) echo "dc-up: only mongo runs in a Coder workspace." >&2; return 1 ;;
  esac
}
dc-down() { 326-db stop; }
mongo-dev() { 326-db shell "$@"; }

alias ni='npm install'
alias nr='npm run'
alias ns='npm start'
alias nt='npm test'
alias nrd='npm run dev'

alias GET='curl -sS -X GET'
alias POST='curl -sS -X POST -H "Content-Type: application/json"'
alias PUT='curl -sS -X PUT -H "Content-Type: application/json"'
alias DELETE='curl -sS -X DELETE'
jcurl() { curl -sS "$@" | jq .; }
alias listening='lsof -i -P -n | grep LISTEN'

alias ll='ls -lAh --color=auto --group-directories-first'
alias grep='grep --color=auto'
alias gs='git status'
alias gl='git log --oneline --graph --decorate -20'
alias gd='git diff'

if [[ $- == *i* && -z "${_326_BANNER:-}" ]]; then
  export _326_BANNER=1
  echo ""
  echo "  COMPSCI 326 Web Programming on CICS Coder"
  printf "  Node %s  ·  npm %s\n" "$(node -v 2>/dev/null)" "$(npm -v 2>/dev/null)"
  echo "  MongoDB:  dc-up mongo   (shell: mongo-dev, stop: dc-down)"
  echo "  Check the workspace:  326-check"
  echo ""
fi
