#!/usr/bin/env bash
set -euo pipefail

# Get currently focused window and active workspace IDs
focused_win=$(niri msg --json focused-window)
focused_id=$(echo "$focused_win" | jq -r '.id // empty')
ws_id=$(niri msg --json workspaces | jq -r '.[] | select(.is_focused) | .id')

# Exit if there is no focused window on the workspace
[[ -z "$focused_id" || -z "$ws_id" ]] && exit 0

# Determine target width based on the focused window's current width vs. output width
# If the focused window is already > 75% of the output width, shrink all to 50%; otherwise expand to 100%
win_width=$(echo "$focused_win" | jq -r '.layout.tile_size[0]')
output_width=$(niri msg --json focused-output | jq -r '.logical.width')

if awk "BEGIN {exit !($win_width > ($output_width * 0.75))}"; then
    target="50%"
else
    target="100%"
fi

# Collect one window ID per column on the active workspace (ignoring floating windows)
window_ids=$(niri msg --json windows | jq -r --argjson ws "$ws_id" '
    [ .[] | select(.workspace_id == $ws and (.is_floating | not)) ]
    | unique_by(.layout.pos_in_scrolling_layout[0])
    | .[].id
')

# Optional: smooth visual transition while resizing multiple columns
niri msg action do-screen-transition --delay-ms=50

for id in $window_ids; do
    niri msg action focus-window --id "$id"
    niri msg action set-column-width "$target"
done

# Restore original window focus
niri msg action focus-window --id "$focused_id"

