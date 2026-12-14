eval $(/opt/homebrew/bin/brew shellenv)
case `uname` in
  Darwin)
    # commands for OS X go here
  ;;
  Linux)
    # commands for Linux go here
    if [ -z "$DISPLAY" ] && [ -n "$XDG_VTNR" ] &&  [ "$XDG_VTNR" -eq 1 ]; then
        exec startx
    fi
  ;;
esac
# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

# added by Snowflake SnowSQL installer v1.2
export PATH=/Applications/SnowSQL.app/Contents/MacOS:$PATH
