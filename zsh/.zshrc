# Path to your oh-my-zsh installation.
export ZSH=~/.oh-my-zsh

# Set name of the theme to load. Optionally, if you set this to "random"
# it'll load a random theme each time that oh-my-zsh is loaded.
# See https://github.com/robbyrussell/oh-my-zsh/wiki/Themes
ZSH_THEME=""
# Drop duplicate PATH/fpath entries.
typeset -U path fpath
fpath+=$HOME/.zsh/pure
# Moved here, before oh-my-zsh, so oh-my-zsh's single compinit call picks the
# directory up. Docker Desktop's version also ran a second, uncached compinit.
# The following lines have been added by Docker Desktop to enable Docker CLI completions.
fpath=(~/.docker/completions $fpath)
# End of Docker CLI completions
plugins=(
  git
  tmux
  kubectl
  z
)
if (( $+commands[fzf] )); then
  export FZF_BASE=$commands[fzf]
  plugins+=(fzf)
fi
ZSH_TMUX_AUTOSTART=false
ZSH_TMUX_AUTOSTART_ONCE=false
ZSH_TMUX_AUTOQUIT=true
ZSH_TMUX_AUTOCONNECT=false
# Skip compaudit's permission scan of every fpath directory on each startup.
ZSH_DISABLE_COMPFIX=true
source $ZSH/oh-my-zsh.sh

# autoload
autoload -U promptinit; promptinit
autoload -U colors; colors
autoload -U +X bashcompinit && bashcompinit

# theme
prompt pure

#completion
(( $+commands[terraform] )) && complete -o nospace -C $commands[terraform] terraform
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# aliases
alias v="nvim"
alias v.="nvim ."

for file in ~/.alias_*; do
    . "$file"
done

# OS Specific config
case $OSTYPE in
  darwin*) _os=Darwin ;;
  linux*)  _os=Linux ;;
  *)       _os=$(uname) ;;
esac
source "${ZDOTDIR:-${HOME}}/.${_os}.zshrc"
# `z` comes from the oh-my-zsh z plugin. kubectl completion comes from the
# oh-my-zsh kubectl plugin, which caches it and refreshes it in the background.

export FZF_DEFAULT_COMMAND='rg --files --hidden -g "!.git"'
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh


# shows k8s context in right prompt
RPROMPT='%{$fg[blue]%}($ZSH_KUBECTL_PROMPT)%{$reset_color%}'
# shows k8s context in left prompt
# PROMPT=$PROMPT'($ZSH_KUBECTL_PROMPT) '

# path
export GOPATH=$HOME/go
export PATH="$GOPATH/bin:/usr/local/go/bin:$PATH"
export PATH=$PATH:~/.cargo/bin
export PATH=~/.npm-global/bin:$PATH
export N_PREFIX="$HOME/n"; [[ :$PATH: == *":$N_PREFIX/bin:"* ]] || PATH="$N_PREFIX/bin:$PATH"  # Added by n-install (see http://git.io/n-install-repo).
export PATH="$HOME/.yarn/bin:$PATH"
# for aws cli
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.gem/ruby/2.5.0/bin:$PATH"

# scalaenv and sbtenv were initialized here (about 450ms per shell including
# rehash) but had no versions installed. To restore, see git history.

# pyenv: put shims on PATH directly instead of `eval "$(pyenv init --path)"`,
# which starts a bash subprocess and runs `pyenv rehash` on every shell.
# `pyenv install` rehashes on its own; run `pyenv rehash` by hand if a new
# command from a pip install is not found.
export PYENV_ROOT="$HOME/.pyenv"
path=($PYENV_ROOT/shims $path)
export PIPENV_VENV_IN_PROJECT="enabled"

export EDITOR=$commands[nvim]

# Helper Functions
export_proxy_vars() {
  local minikube_no_proxy="10.96.0.0/12,192.168.99.0/24,192.168.39.0/24"
  export http_proxy=http://localhost:3128
  export HTTP_PROXY=$http_proxy
  export https_proxy=http://localhost:3128
  export HTTPS_PROXY=$https_proxy
  export no_proxy="localhost,127.0.0.1,$minikube_no_proxy"
  export NO_PROXY=$no_proxy
}

# Python
#export WORKON_HOME=$HOME/.virtualenvs   # optional
#export PROJECT_HOME=$HOME/projects      # optional
#source /usr/bin/virtualenvwrapper.sh
#

checkport() {
  sudo lsof -n -i :$1| grep LISTEN
}

killport() {
  PID=$(echo $(lsof -n -i4TCP:$1) | awk 'NR==1{print $11}')
  kill -9 $PID
}

docker_proxy_on() {
  new_config="`cat ~/.docker/config.json | jq --arg http_proxy $http_proxy --arg https_proxy $https_proxy  '. + {proxies: {default: {httpProxy:$http_proxy, httpsProxy: $https_proxy, noProxy: "localhost"}}}'`"
  echo $new_config > ~/.docker/config.json
}

proxy_on() {
  local new_config
  sudo systemctl start squid
  export_proxy_vars
  docker_proxy_on
  echo "proxy started"
}

docker_proxy_off() {
  new_config="`cat ~/.docker/config.json | jq 'del(.proxies)'`"
  echo $new_config > ~/.docker/config.json
}

# cat dockerconfigtest.json | jq 'del(.proxies)' | jq --arg http_proxy $http_proxy --arg https_proxy $https_proxy  '. + {proxies: {default: {httpProxy:$http_proxy, httpsProxy: $https_proxy}}}'
proxy_off() {
  local new_config
  sudo systemctl stop squid
  unset http_proxy
  unset HTTP_PROXY
  unset https_proxy
  unset HTTPS_PROXY
  unset no_proxy
  unset NO_PROXY
  # echo $(cat ~/.docker/config.json | jq 'del(.proxies)')
  docker_proxy_off
  echo "proxy stopped"
}

test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"

# OS Specific config that needs to run last
case $_os in
  Darwin)
    # commands for OS X go here
    source ${HOMEBREW_PREFIX}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    source ${HOMEBREW_PREFIX}/share/zsh-autosuggestions/zsh-autosuggestions.zsh
    source ${HOMEBREW_PREFIX}/etc/zsh-kubectl-prompt/kubectl.zsh

    source ${HOMEBREW_PREFIX}/Caskroom/google-cloud-sdk/latest/google-cloud-sdk/completion.zsh.inc
  ;;
  Linux)
    # commands for Linux go here
  ;;
esac
unset _os

# Machine-specific settings and secrets.
# This file lives only in $HOME and is not tracked in the dotfiles repo.
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
