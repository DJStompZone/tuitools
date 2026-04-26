#!/usr/bin/env bash

MODULE_NAME="TuiTools"
MODULE_BANNER="DJ Stomp 2026"
MODULE_TAGLINE="No Rights Reserved"
MODULE_REVISION="v0.1.2 04/26/2026"

term_rows=0
term_cols=0
start_epoch="$(date +%s)"
last_line=""
spinner_index=0
declare -a spinner_frames=('/' '-' '\' '|')


command_exists() {
  command -v "$1" >/dev/null 2>&1
}

supports_color() {
  [[ -t 1 ]] && [[ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]]
}

if supports_color; then
  c_reset="$(tput sgr0)"
  c_bold="$(tput bold)"
  c_dim="$(tput dim)"
  c_red="$(tput setaf 1)"
  c_green="$(tput setaf 2)"
  c_yellow="$(tput setaf 3)"
  c_blue="$(tput setaf 4)"
  c_magenta="$(tput setaf 5)"
  c_cyan="$(tput setaf 6)"
  c_white="$(tput setaf 7)"
else
  c_reset=""
  c_bold=""
  c_dim=""
  c_red=""
  c_green=""
  c_yellow=""
  c_blue=""
  c_magenta=""
  c_cyan=""
  c_white=""
fi

gradient_factory() {
  # Usage:
  #    gradient_factory "Text" "StartRGB" "EndRGB" [delay]
  #
  # Example
  #    gradient_factory "Success" "0,255,0" "255,255,0" 0.1
  local text="$1"
  local delay="${4:-0}"
  
  local rs gs bs re ge be
  IFS=',' read -r rs gs bs <<< "$2"
  IFS=',' read -r re ge be <<< "$3"
  
  local width len padding i r g b
  width="$(tput cols)"
  len="${#text}"
  padding=$(((width - len) / 2))
  [[ $padding -lt 0 ]] && padding=0

  printf "%${padding}s" ""

  for ((i = 0; i < len; i++)); do
    local factor=$(( i * 1000 / (len > 1 ? len - 1 : 1) ))
    r=$(( rs + (re - rs) * factor / 1000 ))
    g=$(( gs + (ge - gs) * factor / 1000 ))
    b=$(( bs + (be - bs) * factor / 1000 ))
    printf "\e[38;2;%d;%d;%dm%s" "$r" "$g" "$b" "${text:$i:1}"
  done
  printf "\e[0m\n"

  if [[ "$delay" != "0" ]]; then
    if [[ "$delay" -gt 100 ]]; then
      local sec=$(( delay / 1000 ))
      local ms=$(( delay % 1000 ))
      sleep "${sec}.${ms}"
    else
      sleep "$delay"
    fi
  fi
}


print_gradient_centered() {
  gradient_factory "$1" "0,255,0" "165,255,0" "$2"
}

print_gradient_centered_alt() {
  gradient_factory "$1" "255,0,0" "255,0,165" "$2"
}

print_gradient_centered_alt2() {
  gradient_factory "$1" "0,0,255" "0,165,255" "$2"
}

print_gradient_centered_alt3() {
  gradient_factory "$1" "0,255,0" "165,255,165" "$2"
}


loading_() {
  local width=40
  local term_width padding i percent j g
  term_width="$(tput cols)"
  padding=$(((term_width - width) / 2))

  for ((i = 0; i <= width; i += 1)); do
    percent=$((i * 100 / width))
    printf "\r%${padding}s[" ""
    for ((j = 0; j < i; j += 1)); do
      g=$((165 * j / width))
      printf "\e[38;2;255;%d;0m#" "$g"
    done
    printf "%$((width - i))s] %3d%%" "" "$percent"
    printf "\e[0m"
    sleep 0.05
  done
  echo -e "\n"
}

hr() {
  local width="$1"
  local char="${2:--}"
  printf '%*s' "$width" '' | tr ' ' "$char"
}

fit_text() {
  local text="$1"
  local width="$2"
  if (( width < 4 )); then
    printf '%s' "$text"
    return
  fi
  if (( ${#text} > width )); then
    printf '%s...' "${text:0:width-3}"
  else
    printf '%s' "$text"
  fi
}
