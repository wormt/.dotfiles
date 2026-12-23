#!/bin/sh
set -eu

ts='/org/gnome/shell/extensions/tilingshell'
wm='/org/gnome/desktop/wm/keybindings'

bind() { /usr/bin/dconf write "$1" "['$2']"; }

set_dir() {
  dir=$1 fkey=$2 arrow=$3
  bind "${ts}/focus-window-${dir}" "<Control><Alt><Shift><Super>${fkey}"
  bind "${ts}/move-window-${dir}" "<Control><Alt><Super>${fkey}"
  bind "${ts}/span-window-${dir}" "<Control><Shift><Super>${fkey}"
  bind "${wm}/move-to-monitor-${dir}" "<Super><Shift>${arrow}"
}

set_dir left  XF86Tools   Left
set_dir down  XF86Launch5 Down
set_dir up    XF86Launch6 Up
set_dir right XF86Launch7 Right
