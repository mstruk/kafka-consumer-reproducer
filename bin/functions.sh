#!/bin/bash

open_tab() {
  COMMAND=$1
  osascript <<EOF
    tell application "Terminal"
      activate
      tell application "System Events" to keystroke "t" using {command down}
      repeat while delay
        delay 0.1
      end repeat
      do script "$COMMAND" in front window
    end tell
EOF
}

open_tab2() {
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