# ====================================
# Login Shell Environment (.zprofile)
# Runs once at login — PATH and env setup only
# ====================================

# --------- Homebrew ---------
eval "$(/opt/homebrew/bin/brew shellenv)"
# curl is keg-only; put it ahead of Apple's older /usr/bin/curl
export PATH="/opt/homebrew/opt/curl/bin:$PATH"

# --------- OrbStack ---------
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

# --------- Visual Studio Code ---------
export PATH="$PATH:/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
