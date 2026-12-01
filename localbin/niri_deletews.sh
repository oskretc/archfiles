#!/usr/bin/env bash

# Fetch all existing non-null workspace names and pass them to Vicinae
SELECTED=$(niri msg --json workspaces | jq -r '.[] | select(.name != null) | .name' | vicinae dmenu -p "Unset workspace name...")

# Exit if nothing was selected or menu was cancelled
[ -z "$SELECTED" ] && exit 0

# Focus the chosen workspace, then unset its name
niri msg action focus-workspace "$SELECTED"
niri msg action unset-workspace-name

