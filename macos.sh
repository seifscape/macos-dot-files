#!/usr/bin/env zsh
# macos.sh — macOS settings that differ from Apple's defaults.
# Run by hand on a new Mac; install.sh does not call it. Safe to run again.
# The first time it sees a setting it saves the original value in macos-restore.sh
# next to this file; run that to undo everything (this Mac only, not tracked in git).
# More settings to pick from: https://macos-defaults.com

set -euo pipefail

restore="${0:A:h}/macos-restore.sh"
changed=0

# undo <setting> <command>: add an undo command to the restore script, unless
# that setting is already in it. The first value saved is the original one.
undo() {
  if [[ ! -e "$restore" ]]; then
    print -r -- "#!/usr/bin/env zsh
trap 'killall Dock Finder' EXIT" > "$restore"
    chmod +x "$restore"
  fi
  grep -qF -- "$1 " "$restore" || print -r -- "$2 # $1 " >> "$restore"
}

# put <domain> <key> <-type> <value>: like `defaults write`, but skips values
# that are already set and records the old one. Scalars only, no arrays/dicts.
put() {
  local old type new="$4"
  if old=$(defaults read "$1" "$2" 2>/dev/null); then
    type=$(defaults read-type "$1" "$2")   # "Type is boolean"
    type=${type##* }
    if [[ $type == boolean ]]; then
      [[ $old == 1 ]] && old=true || old=false
    fi
    undo "$1 $2" "defaults write ${(q)1} ${(q)2} -$type ${(q)old}"
    [[ "$old" == "$new" && "$type" == ${3#-}* ]] && return 0
  else
    undo "$1 $2" "defaults delete ${(q)1} ${(q)2}"
  fi
  defaults write "$1" "$2" "$3" "$new"
  changed=1
  echo "set $2 = $new"
}

# ── Dock ──────────────────────────────────────────────────────────────────
put com.apple.dock autohide -bool true
put com.apple.dock autohide-delay -float 0                # no pause before it appears
put com.apple.dock autohide-time-modifier -float 0.15     # quick slide
put com.apple.dock tilesize -float 69
put com.apple.dock mru-spaces -bool false                 # keep Spaces in a fixed order
put com.apple.dock scroll-to-open -bool true              # scroll up on a Dock icon to see its windows
put com.apple.dock expose-group-apps -bool true      # Mission Control: group windows by app

# ── Finder ────────────────────────────────────────────────────────────────
put com.apple.finder ShowPathbar -bool true
put com.apple.finder _FXSortFoldersFirst -bool true
put com.apple.finder _FXEnableColumnAutoSizing -bool true   # columns fit file names
put -g AppleShowAllExtensions -bool true
put com.apple.desktopservices DSDontWriteNetworkStores -bool true   # no .DS_Store on network drives
put com.apple.finder FXDefaultSearchScope -string SCcf   # search the current folder first
put com.apple.finder NewWindowTarget -string PfHm        # new windows open the home folder
put com.apple.finder NewWindowTargetPath -string "file://$HOME/"

# ── Keyboard ──────────────────────────────────────────────────────────────
# Holding a key repeats it instead of showing the accent menu.
put -g ApplePressAndHoldEnabled -bool false
put -g KeyRepeat -int 2
put -g InitialKeyRepeat -int 15

# ── Appearance, mouse, windows ────────────────────────────────────────────
put -g AppleInterfaceStyleSwitchesAutomatically -bool true   # light by day, dark by night
put -g com.apple.mouse.scaling -float 0.875
put -g NSQuitAlwaysKeepsWindows -bool true                   # reopen windows when an app relaunches

# macOS edge tiling off: a tiling window manager (Spaceman or OmniWM) does it.
put com.apple.WindowManager EnableTilingByEdgeDrag -bool false
put com.apple.WindowManager EnableTopTilingByEdgeDrag -bool false
put com.apple.WindowManager EnableTiledWindowMargins -bool false

# ── Xcode ─────────────────────────────────────────────────────────────────
put com.apple.dt.Xcode ShowBuildOperationDuration -bool true

# ── Touch ID for sudo ─────────────────────────────────────────────────────
# sudo_local survives macOS updates. Left alone if it already exists.
if [[ ! -e /etc/pam.d/sudo_local ]]; then
  sed 's/^#auth/auth/' /etc/pam.d/sudo_local.template | sudo tee /etc/pam.d/sudo_local >/dev/null
  undo sudo_local "sudo rm /etc/pam.d/sudo_local"
fi

if (( changed )); then
  killall Dock Finder 2>/dev/null || true
  echo "Done. Log out and back in for the keyboard, mouse and appearance settings."
  echo "To undo: $restore"
else
  echo "Nothing to change."
fi
