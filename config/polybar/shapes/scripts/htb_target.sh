#!/usr/bin/env bash
TARGET_FILE="$HOME/.config/polybar/shapes/scripts/target"

if [[ -s "$TARGET_FILE" ]]; then
  read -r ip_address machine_name < "$TARGET_FILE" || true
  if [[ -n "${ip_address:-}" && -n "${machine_name:-}" ]]; then
    echo "$ip_address - $machine_name"
  elif [[ -n "${ip_address:-}" ]]; then
    echo "$ip_address"
  else
    echo "No target"
  fi
else
  echo "No target"
fi
