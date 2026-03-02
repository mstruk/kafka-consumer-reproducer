#!/bin/bash

#
# This script only works on macOS
#

open_tab() {
  local COMMAND=$1
  osascript <<EOF
    tell application "Terminal"
      activate
      tell application "System Events" to keystroke "t" using {command down}
      delay 0.5
      do script "$COMMAND" in tab (count tabs of window 1) of window 1
    end tell
EOF
}

open_window() {
  local CMD=$1
  osascript <<EOF
    tell application "Terminal"
      if not (exists window 1) then
        do script "$CMD"
      else
        activate
        tell window 1
          set newTab to (do script "$CMD")
          set current settings of newTab to settings set "Basic"
        end tell
      end if
    end tell
EOF
}