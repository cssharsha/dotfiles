#!/usr/bin/env bash
set -euo pipefail

# Format HH:MM and TZ abbreviation from the zone
fmt() {
  TZ="$1" date +"%Z %H:%M"
}

pacific=$(fmt "America/Los_Angeles")

printf "%s" "$pacific"
