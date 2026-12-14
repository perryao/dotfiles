# vim: set ft=zsh:

# Homebrew completions: /opt/homebrew/share/zsh/site-functions is already on
# fpath (from `brew shellenv` in .zprofile) before oh-my-zsh runs compinit.
# A second `compinit` call here used to rebuild ~/.zcompdump on every shell.

# Add Visual Studio Code (code)
path+=("/Applications/Visual Studio Code.app/Contents/Resources/app/bin")


# fix for jabba installed through homebrew
# see: https://github.com/shyiko/jabba/issues/452
JABBA_HOME=$HOME/.jabba
JABBA_HOME_TO_EXPORT=\$HOME/.jabba

_jabba() {
    local fd3=$(mktemp /tmp/jabba-fd3.XXXXXX)
    (JABBA_SHELL_INTEGRATION=ON `which jabba` "$@" 3>| ${fd3})
    local exit_code=$?
    eval $(cat ${fd3})
    rm -f ${fd3}
    return ${exit_code}
}

# Equivalent of `_jabba use default`, without running jabba twice per shell.
if [[ -r $JABBA_HOME/default.alias ]]; then
    _jabba_default=$(<$JABBA_HOME/default.alias)
    if [[ -d $JABBA_HOME/jdk/$_jabba_default/Contents/Home ]]; then
        export JAVA_HOME_BEFORE_JABBA=$JAVA_HOME
        export JAVA_HOME=$JABBA_HOME/jdk/$_jabba_default/Contents/Home
        path=($JAVA_HOME/bin $path)
    fi
    unset _jabba_default
fi
