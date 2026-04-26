#!/usr/bin/env bash

MODULE_NAME="TuiTools"
MODULE_BANNER="DJ Stomp 2026"
MODULE_TAGLINE="No Rights Reserved"
MODULE_REVISION="v0.1.3 04/26/2026"

term_rows=0
term_cols=0
start_epoch="$(date +%s)"
last_line=""
spinner_index=0
spinner_frames=('/' '-' '\' '|')

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

supports_color() {
  [[ -t 1 ]] && command_exists tput && [[ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]]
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

sleep_for_delay() {
  local delay="${1:-0}"

  case "$delay" in
    ""|0|0.0|0.00|0.000)
      return 0
      ;;
    *[!0-9.]*|*.*.*)
      return 0
      ;;
  esac

  sleep "$delay"
}

term_width_or_default() {
  local fallback="${1:-80}"
  local width

  width="$(tput cols 2>/dev/null || printf '%s' "$fallback")"

  case "$width" in
    ''|*[!0-9]*)
      printf '%s' "$fallback"
      ;;
    *)
      printf '%s' "$width"
      ;;
  esac
}

substr_portable() {
  local text="$1"
  local start="$2"
  local length="$3"

  printf '%s' "$text" | cut -c "$((start + 1))-$((start + length))"
}

gradient_factory() {
  # Usage:
  #    gradient_factory "Text" "StartRGB" "EndRGB" [delay]
  #
  # Example
  #    gradient_factory "Success" "0,255,0" "255,255,0" 0.1
  local text="$1"
  local start_rgb="$2"
  local end_rgb="$3"
  local delay="${4:-0}"

  local rs gs bs re ge be
  IFS=',' read -r rs gs bs <<< "$start_rgb"
  IFS=',' read -r re ge be <<< "$end_rgb"

  local width len padding i r g b factor char
  width="$(term_width_or_default 80)"
  len="${#text}"
  padding=$(((width - len) / 2))
  [[ $padding -lt 0 ]] && padding=0

  printf "%${padding}s" ""

  for ((i = 0; i < len; i++)); do
    factor=$((i * 1000 / (len > 1 ? len - 1 : 1)))
    r=$((rs + (re - rs) * factor / 1000))
    g=$((gs + (ge - gs) * factor / 1000))
    b=$((bs + (be - bs) * factor / 1000))
    char="$(substr_portable "$text" "$i" 1)"
    printf "\e[38;2;%d;%d;%dm%s" "$r" "$g" "$b" "$char"
  done

  printf "\e[0m\n"
  sleep_for_delay "$delay"
}

# -- Legacy Support Shims --

print_gradient_centered() {
  gradient_factory "$1" "0,255,0" "165,255,0" "${2:-0}"
}

print_gradient_centered_alt() {
  gradient_factory "$1" "255,0,0" "255,0,165" "${2:-0}"
}

print_gradient_centered_alt2() {
  gradient_factory "$1" "0,0,255" "0,165,255" "${2:-0}"
}

print_gradient_centered_alt3() {
  gradient_factory "$1" "0,255,0" "165,255,165" "${2:-0}"
}

# ---------------------------

loading_() {
  local width=40
  local term_width padding i percent j g

  term_width="$(term_width_or_default 80)"
  padding=$(((term_width - width) / 2))
  [[ $padding -lt 0 ]] && padding=0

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

  printf '\n\n'
}

hr() {
  local width="$1"
  local char="${2:--}"

  printf '%*s' "$width" '' | tr ' ' "$char"
}

fit_text() {
  local text="$1"
  local width="$2"

  if ((width < 4)); then
    printf '%s' "$text"
    return
  fi

  if ((${#text} > width)); then
    printf '%s...' "$(substr_portable "$text" 0 "$((width - 3))")"
  else
    printf '%s' "$text"
  fi
}
