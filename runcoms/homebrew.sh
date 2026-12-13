if [[ "$OSTYPE" == darwin* ]]; then
   export PATH="/opt/homebrew/bin:${PATH}"
   FPATH="$(brew --prefix)/share/zsh/site-functions:${FPATH}" # completions for brew and brew-installed apps
fi
