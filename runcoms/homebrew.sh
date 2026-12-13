if [[ "$OSTYPE" == darwin* ]]; then
   export PATH="/opt/homebrew/bin:${PATH}"
   FPATH="$(brew --prefix)/share/zsh/site-functions:${FPATH}" # completions for brew and brew-installed apps
fi


# Workbrew (https://workbrew.com/) is a brew wrapper that is designed for corporate installations
#  It's goal is to make managing who installed what and keeping it patched
#  But part of its implementation is to take over the brew installation, changing the owner of those folders from `root` to `workbrew`. This plays havoc with zsh completions as the completion framework considers completions that appear in a non-root/non-user owned directory to be a security risk (since they are a vector for code injection). Workbrew's documentation doesn't properly address how to fix this. I ended up doing the following - replacing the whole `compinit` call - in order to ignore the 'insecure' directories.

# This test isn't the best
#  Claude's suggestion was [[ "$(command -v brew)" == */workbrew/* ]]
# But workbrew is added to the path by `pathhelper` which I believe doesn't occur until prezto kicks it off...
#  at which point it's too late.
# For now I'll just test for it's installation directory and hope that doesn't change per site
if [[ -d  /opt/workbrew ]]; then

  # In .zshrc or .zshenv, before ~/.zprezto/init.zsh or any other tool runs `compinit`
  # Swaps -i for -u on every compinit call, so insecure fpath directories (e.g.
  # Homebrew's under Workbrew) are used instead of dropped. The real compinit
  # re-autoloads itself when it finishes, which removes this wrapper, so the
  # wrapper copies itself back afterwards.
  _compinit_u() {
    # print -u2 "compinit with: $@" # for diagnostics
    unfunction compinit
    autoload -Uz compinit
    compinit -u "${@:#-i}"
    local ret=$?
    functions -c _compinit_u compinit
    return ret
  }
  functions -c _compinit_u compinit
fi
