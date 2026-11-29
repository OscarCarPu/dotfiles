#!/bin/bash
set -euo pipefail

# Verify wpctl is installed (part of WirePlumber/PipeWire)
if ! command -v wpctl &> /dev/null; then
    echo "Error: wpctl not found" >&2
    exit 1
fi

# Feedback above fullscreen windows, where the bar is hidden.
peek() {
    "$(dirname "$(readlink -f "$0")")/fullscreen_peek.sh" || true
}

case "${1:-}" in
  up)
    wpctl set-volume -l 2.0 @DEFAULT_AUDIO_SINK@ 5%+
    peek
  ;;
  down)
    wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
    peek
  ;;
  mute)
    wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
    peek
  ;;
  mic-mute)
    wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
  ;;
  get)
    wpctl get-volume @DEFAULT_AUDIO_SINK@
  ;;
  *)
    echo "Usage: $0 [up|down|mute|get]" >&2
    exit 1
  ;;
esac
