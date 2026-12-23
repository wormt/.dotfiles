#!/bin/sh
# Generate ~/.config/monitors.xml for GNOME/Mutter with all external connector
# combinations for the 3 - 2 - 1 display layout:
#   3 (left):            DELL S2725QS (serial HQ8GT84)  1920x1080@60.000  scale 1    (0, 0)
#   2 (middle, primary): DELL S2725QS (serial 668GT84)  1920x1080@60.000  scale 1    (1920, 0)
#   1 (right, built-in): AUO eDP-1 (0x263d or 0x4a90)   1920x1080         scale 1.25 (3840, 216)

set -eu

OUT="${1:-${XDG_CONFIG_HOME:-$HOME/.config}/monitors.xml}"
OUT_DIR="$(dirname "$OUT")"

CONNECTORS="
HDMI-1 HDMI-2
DP-1 DP-2 DP-3 DP-4 DP-5 DP-6 DP-7 DP-8
DVI-I-1 DVI-I-2 DVI-I-3 DVI-I-4
"

BUILTIN_PANELS="
AUO:0x4a90:0x00000000:60.049
AUO:0x263d:0x00000000:60.031
"

mkdir -p "$OUT_DIR"

TMP="$(mktemp "${OUT}.XXXXXX")"
trap 'rm -f "$TMP"' EXIT HUP INT TERM

{
  printf '<monitors version="2">\n'

  for panel in $BUILTIN_PANELS; do
    p_vendor=$(printf '%s' "$panel" | cut -d: -f1)
    p_prod=$(printf '%s' "$panel" | cut -d: -f2)
    p_serial=$(printf '%s' "$panel" | cut -d: -f3)
    p_rate=$(printf '%s' "$panel" | cut -d: -f4)

    for c3 in $CONNECTORS; do
      for c2 in $CONNECTORS; do
        [ "$c3" = "$c2" ] && continue

        cat <<EOF
  <configuration>
    <layoutmode>logical</layoutmode>
    <logicalmonitor>
      <x>0</x>
      <y>0</y>
      <scale>1</scale>
      <monitor>
        <monitorspec>
          <connector>${c3}</connector>
          <vendor>DEL</vendor>
          <product>DELL S2725QS</product>
          <serial>HQ8GT84</serial>
        </monitorspec>
        <mode>
          <width>1920</width>
          <height>1080</height>
          <rate>60.000</rate>
        </mode>
      </monitor>
    </logicalmonitor>
    <logicalmonitor>
      <x>1920</x>
      <y>0</y>
      <scale>1</scale>
      <primary>yes</primary>
      <monitor>
        <monitorspec>
          <connector>${c2}</connector>
          <vendor>DEL</vendor>
          <product>DELL S2725QS</product>
          <serial>668GT84</serial>
        </monitorspec>
        <mode>
          <width>1920</width>
          <height>1080</height>
          <rate>60.000</rate>
        </mode>
      </monitor>
    </logicalmonitor>
    <logicalmonitor>
      <x>3840</x>
      <y>216</y>
      <scale>1.25</scale>
      <monitor>
        <monitorspec>
          <connector>eDP-1</connector>
          <vendor>${p_vendor}</vendor>
          <product>${p_prod}</product>
          <serial>${p_serial}</serial>
        </monitorspec>
        <mode>
          <width>1920</width>
          <height>1080</height>
          <rate>${p_rate}</rate>
        </mode>
      </monitor>
    </logicalmonitor>
  </configuration>
EOF
      done
    done
  done

  printf '</monitors>\n'
} > "$TMP"

if [ -f "$OUT" ]; then
  cp -p "$OUT" "${OUT}.bak"
fi

mv "$TMP" "$OUT"
trap - EXIT HUP INT TERM

printf 'Wrote %s\n' "$OUT"
