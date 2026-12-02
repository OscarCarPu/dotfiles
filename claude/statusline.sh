#!/usr/bin/env bash
# Claude Code status line: model · effort · context bar · 5h / 7d usage left + time to reset
# Receives the status line JSON payload on stdin.
set -uo pipefail

input=$(cat)

# One jq pass, one value per line (model names contain spaces).
{
  read -r model
  read -r effort
  read -r pct
  read -r h5_used
  read -r h5_reset
  read -r d7_used
  read -r d7_reset
} < <(jq -r '
  (.model.display_name // "?"),
  (.effort.level // "-"),
  (.context_window.used_percentage // 0 | floor),
  (.rate_limits.five_hour.used_percentage // "-" | if type == "number" then floor else . end),
  (.rate_limits.five_hour.resets_at // "-"),
  (.rate_limits.seven_day.used_percentage // "-" | if type == "number" then floor else . end),
  (.rate_limits.seven_day.resets_at // "-")
' <<<"$input")

[[ $pct =~ ^[0-9]+$ ]] || pct=0

esc=$'\033'
reset="${esc}[0m"; dim="${esc}[2m"; bold="${esc}[1m"
cyan="${esc}[36m"; magenta="${esc}[35m"
green="${esc}[32m"; yellow="${esc}[33m"; red="${esc}[31m"
sep="  ${dim}·${reset}  "

color_for() {
  if   (( $1 > 75 )); then printf '%s' "$red"
  elif (( $1 > 50 )); then printf '%s' "$yellow"
  else                     printf '%s' "$green"
  fi
}

# Seconds until epoch $1 → "3d4h" / "2h10m" / "12m"
until_reset() {
  local s=$(( $1 - $(date +%s) ))
  (( s < 0 )) && s=0
  local d=$(( s / 86400 )) h=$(( s % 86400 / 3600 )) m=$(( s % 3600 / 60 ))
  if   (( d > 0 )); then printf '%dd%dh' "$d" "$h"
  elif (( h > 0 )); then printf '%dh%02dm' "$h" "$m"
  else                   printf '%dm' "$m"
  fi
}

# "5h 74% left ↻2h10m", colored by how much is used
limit_seg() {
  local label=$1 used=$2 at=$3
  [[ $used =~ ^[0-9]+$ ]] || return
  local col; col=$(color_for "$used")
  local s="${dim}${label}${reset} ${col}$(( 100 - used ))%${reset}"
  [[ $at =~ ^[0-9]+$ ]] && s+=" ${dim}↻$(until_reset "$at")${reset}"
  printf '%s' "$s"
}

col=$(color_for "$pct")

width=12
filled=$(( (pct * width + 50) / 100 ))
(( filled > width )) && filled=$width
(( filled < 0 )) && filled=0
empty=$(( width - filled ))

bar=""; for ((i = 0; i < filled; i++)); do bar+="█"; done
rest=""; for ((i = 0; i < empty;  i++)); do rest+="░"; done

out="${cyan}${bold}${model}${reset}"
[[ $effort != "-" ]] && out+="${sep}${magenta}effort ${effort}${reset}"
out+="${sep}${col}${bar}${reset}${dim}${rest}${reset} ${col}${pct}%${reset} ${dim}ctx${reset}"

h5=$(limit_seg 5h "$h5_used" "$h5_reset")
d7=$(limit_seg 7d "$d7_used" "$d7_reset")
[[ -n $h5 ]] && out+="${sep}${h5}"
[[ -n $d7 ]] && out+="${sep}${d7}"

printf '%s' "$out"
