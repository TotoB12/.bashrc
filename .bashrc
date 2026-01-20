# ~/.bashrc

# ============================================================
# EPITA SM base
# ============================================================

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

if [ -d ~/afs/bin ] ; then
  export PATH=~/afs/bin:$PATH
fi

if [ -d ~/.local/bin ] ; then
  export PATH=~/.local/bin:$PATH
fi

export LANG=en_US.utf8
export NNTPSERVER="news.epita.fr"
export EDITOR=vim
#export EDITOR=emacs

# Color support for less (base kept commented)
#export LESS_TERMCAP_mb=$'\E[01;31m'        # begin blinking
#export LESS_TERMCAP_md=$'\E[01;38;5;74m'   # begin bold
#export LESS_TERMCAP_me=$'\E[0m'            # end mode
#export LESS_TERMCAP_se=$'\E[0m'            # end standout-mode
#export LESS_TERMCAP_so=$'\E[38;5;246m'     # begin standout-mode - info box
#export LESS_TERMCAP_ue=$'\E[0m'            # end underline
#export LESS_TERMCAP_us=$'\E[04;38;5;146m'  # begin underline

alias ls='ls --color=auto'
alias grep='grep --color -n'
PS1='[\u@\h \W]\$ '

# ============================================================
# My additions (interactive only)
# ============================================================

header() {
# --- Startup header ---
# Palette (raw ESC; no \[\] — those are PS1-only)
c_reset=$'\e[0m'
c_dim=$'\e[2m'
c_grn=$'\e[38;5;114m'   # pastel green
c_blu=$'\e[38;5;117m'   # bright blue

hline() { printf '%s\n' "${c_dim}┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈${c_reset}"; }

# Fast local stats
load="$(cut -d' ' -f1-3 /proc/loadavg 2>/dev/null)"
upt="$(uptime -p 2>/dev/null | sed 's/^up //')"

ram="$(awk '
  /MemTotal:/     {t=$2}
  /MemAvailable:/ {a=$2}
  END{
    used=t-a
    printf "%.1f/%.1f GiB used", used/1048576, t/1048576
  }' /proc/meminfo 2>/dev/null)"

disk="$(df -h ~ 2>/dev/null | awk 'NR==2{printf "%s used / %s (%s)", $3, $2, $5}')"

iface="$(ip route show default 2>/dev/null | awk '{print $5; exit}')"
lip="$(ip -4 addr show "$iface" 2>/dev/null | awk '/inet /{print $2}' | cut -d/ -f1 | head -n1)"
ssid=""
if command -v iwgetid >/dev/null 2>&1; then
  ssid="$(iwgetid -r 2>/dev/null)"
fi

# Puppy art (literal)
p1='       __'
p2=$'  (___()\'`;'
p3=$'  /,    /`'
p4=$'  \\\\"--\\\\'

# Header
printf '%b\n' "${c_grn}Welcome back, Antonin${c_reset}"
#curl -s wttr.in/Paris?format="%l:+%t\n"
printf '%b\n' "${c_dim}Paris:${c_reset} ${c_blu}+10°C${c_reset}"
TZ=Europe/Paris date '+%A %d %B %Y — %H:%M:%S %Z'
hline

# Pretty block
printf '%b%s%b    %bLoad:%b   %b%s%b   %bUptime:%b %b%s%b\n' \
  "$c_grn" "$p1" "$c_reset" "$c_dim" "$c_reset" "$c_blu" "${load:-?}" "$c_reset" \
  "$c_dim" "$c_reset" "$c_blu" "${upt:-?}" "$c_reset"

printf '%b%s%b  %bRAM:%b    %b%s%b\n' \
  "$c_grn" "$p2" "$c_reset" "$c_dim" "$c_reset" "$c_blu" "${ram:-?}" "$c_reset"

printf '%b%s%b   %bDisk:%b   %b%s%b\n' \
  "$c_grn" "$p3" "$c_reset" "$c_dim" "$c_reset" "$c_blu" "${disk:-?}" "$c_reset"

if [ -n "$iface" ]; then
  if [ -n "$ssid" ]; then
    net="${iface} (${ssid})"
  else
    net="${iface}"
  fi
  printf '%b%s%b    %bNet:%b    %b%s%b   %bIP:%b %b%s%b\n' \
    "$c_grn" "$p4" "$c_reset" "$c_dim" "$c_reset" "$c_blu" "$net" "$c_reset" \
    "$c_dim" "$c_reset" "$c_blu" "${lip:-no-ip}" "$c_reset"
else
  printf '%b%s%b    %bNet:%b    %bno default route%b\n' \
    "$c_grn" "$p4" "$c_reset" "$c_dim" "$c_reset" "$c_blu" "$c_reset"
fi

hline
printf '\n'
}
header

# --- History ---
export HISTSIZE=50000
export HISTFILESIZE=100000
export HISTTIMEFORMAT='%F %T '
export HISTCONTROL=ignoreboth:erasedups
shopt -s histappend

# --- Shell behavior ---
shopt -s checkwinsize   # fix wrapping after resize
shopt -s autocd         # typing a dir name acts like cd dir
shopt -s cdspell        # fix small typos in cd
shopt -s globstar       # ** recursive globs
shopt -s extglob        # advanced glob patterns
set -o noclobber        # prevent > overwriting existing files (use >| to force)
set -o pipefail         # pipelines fail if any command fails

# --- Pager / less ---
export PAGER=less
export LESS='-R --use-color -Dd+r$ -Du+b$'

# lesspipe: make `less` nicer on non-text files (if available)
if command -v lesspipe >/dev/null 2>&1; then
  eval "$(SHELL=/bin/sh lesspipe)"
fi

# Try to set background to a dark gray (works in some terminals)
printf '\e]11;#1e1e1e\a'

# Enable the EPITA man/less colors (without modifying the base commented lines)
export LESS_TERMCAP_mb=$'\E[01;31m'
export LESS_TERMCAP_md=$'\E[01;38;5;74m'
export LESS_TERMCAP_me=$'\E[0m'
export LESS_TERMCAP_se=$'\E[0m'
export LESS_TERMCAP_so=$'\E[38;5;246m'
export LESS_TERMCAP_ue=$'\E[0m'
export LESS_TERMCAP_us=$'\E[04;38;5;146m'

# Color prompt (keeps the same layout as EPITA base)
if command -v tput >/dev/null 2>&1 && tput setaf 1 >/dev/null 2>&1; then
  __c() { printf '\[\e[%sm\]' "$1"; }
  c_reset=$(__c 0)
  c_dim=$(__c 2)
  c_grn=$(__c '38;5;114')  # pastel green
  c_blu=$(__c '38;5;117')  # bright blue

  PS1="${c_dim}[${c_grn}\u@\h${c_dim} ${c_blu}\W${c_dim}]${c_reset}\$ "
fi

# --- Colors for ls (via ~/.dircolors if you have it) ---
if command -v dircolors >/dev/null 2>&1; then
  eval "$(dircolors -b ~/.dircolors 2>/dev/null || dircolors -b)"
fi

# --- Extra ls shortcuts ---
alias l='ls -CF'
alias la='ls -A'
alias ll='ls -alFh'

# Safer grep coloring (override EPITA base alias)
alias grep='grep --color=auto -n'

# diff color (only if supported by this diff build)
if diff --help 2>&1 | command grep -q -- '--color'; then
  alias diff='diff --color=auto'
fi

# --- Handy aliases ---
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias -- -='cd -'
alias h='history'
alias j='jobs -l'
alias c='clear && header'
alias df='df -h'
alias free='free -h'
alias du1='du -hd1'
alias psa='ps auxf | less'
alias myip='curl -s ifconfig.me || curl -s ipinfo.io/ip'

# sudo helpers
alias please='sudo $(fc -ln -1)'
alias sudo='sudo '

# --- Functions ---
speak() { echo "$1"; }

mkcd () { mkdir -p -- "$1" && cd -- "$1"; }

extract () {
  local f="$1"
  [ -f "$f" ] || { echo "extract: '$f' not found"; return 1; }
  case "$f" in
    *.tar.bz2)   tar xjf "$f"   ;;
    *.tar.gz)    tar xzf "$f"   ;;
    *.tar.xz)    tar xJf "$f"   ;;
    *.tar.zst)   tar --use-compress-program=unzstd -xf "$f" ;;
    *.bz2)       bunzip2 "$f"   ;;
    *.rar)       unrar x "$f"   ;;
    *.gz)        gunzip "$f"    ;;
    *.tar)       tar xf "$f"    ;;
    *.tbz2)      tar xjf "$f"   ;;
    *.tgz)       tar xzf "$f"   ;;
    *.zip)       unzip "$f"     ;;
    *.7z)        7z x "$f"      ;;
    *.Z)         uncompress "$f";;
    *)           echo "extract: unknown format"; return 2;;
  esac
}

# --- Git shortcuts ---
alias gs='git status -sb'
alias ga='git add'
alias gp='git push'
alias gpl='git pull --rebase --autostash'
alias gc='git commit'
alias gca='git commit -a'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gl='git log --oneline --graph --decorate -n 25'

# --- Architecture request helper ---
archi() {
  local id tag

  # 8 chars, lowercase letters + digits, ensure at least one digit
  while :; do
    id="$(LC_ALL=C tr -dc 'a-z0-9' </dev/urandom | head -c 8)"
    [[ "$id" =~ [0-9] ]] && break
  done

  tag="archi-$id"

  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
    echo "archi: not inside a git repository"
    return 1
  }

  git add -A

  if git diff --cached --quiet; then
    echo "archi: nothing to commit (working tree staged is empty)"
    return 1
  fi

  git commit -m "$tag" || return 1
  git tag -a "$tag" -m "$id" || return 1
  git push --follow-tags
}


# --- Keyboard: force US layout (only when X is available), plus prank aliases ---
if command -v setxkbmap >/dev/null 2>&1 && [ -n "${DISPLAY:-}" ]; then
  command setxkbmap us
fi
alias setxkbmap-over='command setxkbmap'
alias setxkbmap='echo "lol nice try"'

# --- Prank: fake update page (GUI only) ---
update() {
  if command -v firefox >/dev/null 2>&1 && [ -n "${DISPLAY:-}" ]; then
    firefox --kiosk --new-window "https://fakeupdate.net/apple/" >/dev/null 2>&1 &
  else
    echo "update: firefox/GUI not available"
  fi
}

# --- Bash completion (NixOS + Ubuntu paths) ---
if [ -r /etc/profile.d/bash_completion.sh ]; then
  . /etc/profile.d/bash_completion.sh
elif [ -r "$HOME/.nix-profile/etc/profile.d/bash_completion.sh" ]; then
  . "$HOME/.nix-profile/etc/profile.d/bash_completion.sh"
elif [ -r /usr/share/bash-completion/bash_completion ]; then
  . /usr/share/bash-completion/bash_completion
elif [ -r /etc/bash_completion ]; then
  . /etc/bash_completion
fi
