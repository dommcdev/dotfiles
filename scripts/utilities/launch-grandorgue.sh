#!/usr/bin/env bash

# ---------------------------------------------------------------------------- #
#   Launch Grandorgue
# ---------------------------------------------------------------------------- #
if flatpak ps | grep -q "net.sourceforge.GrandOrgue"; then
    flatpak kill net.sourceforge.GrandOrgue
    while flatpak ps | grep -q "net.sourceforge.GrandOrgue"; do sleep 0.2; done
fi

# On relaunch, let the previous launcher finish restoring the desktop first.
exec 9>"$XDG_RUNTIME_DIR/grandorgue.lock"
flock -w 10 9 || exit 1

dnd=$(noctalia msg notification-dnd-status) || exit 1
wifi=$(nmcli radio wifi) || exit 1
bluetooth=$(bluetoothctl show | awk '/Powered:/ {print $2}')

cleanup() {
    if [[ -n $midi ]]; then
        kill "$midi" 2>/dev/null
        wait "$midi" 2>/dev/null
    fi
    if [[ -n $silent_module ]]; then
        pactl set-default-sink "$DEFAULT_SINK"
        pactl unload-module "$silent_module"
    fi
    if [[ $bluetooth == yes ]]; then bluetoothctl power on; fi
    if [[ $wifi == enabled ]]; then nmcli radio wifi on; fi
    if [[ $dnd == off ]]; then noctalia msg notification-dnd-set off; fi
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

noctalia msg notification-dnd-set on || exit 1
if [[ $wifi == enabled ]]; then nmcli radio wifi off || exit 1; fi
if [[ $bluetooth == yes ]]; then bluetoothctl power off || exit 1; fi

# Keep the physical output for GrandOrgue's direct PipeWire links.
DEFAULT_SINK=$(pactl get-default-sink) || exit 1
silent_module=$(pactl load-module module-null-sink sink_name=grandorgue_silence) || exit 1
pactl set-default-sink grandorgue_silence || exit 1
while read -r input _; do
    pactl move-sink-input "$input" grandorgue_silence
done < <(pactl list short sink-inputs)

~/.local/bin/fake-pedals 9>&- &
midi=$!

# GrandOrgue discovers the virtual pedal and top-key input at startup.
for i in {1..100}; do
    kill -0 "$midi" 2>/dev/null || exit 1
    grep -q '"Piston Toggle"' /proc/asound/seq/clients && break
    sleep 0.02
done

flatpak run --env=PIPEWIRE_LATENCY="256/48000" net.sourceforge.GrandOrgue -c ~/Vault/GrandOrgue/GrandOrgueConfig 9>&- &
organ=$!

# ---------------------------------------------------------------------------- #
#   Route audio
# ---------------------------------------------------------------------------- #
echo "Routing GrandOrgue to: $DEFAULT_SINK"

for i in {1..60}; do
    kill -0 "$organ" 2>/dev/null || break
    if pw-link -o | grep -q "GrandOrgueAudio:out_0" && \
       pw-link -o | grep -q "GrandOrgueAudio:out_1"; then
        break
    fi
    sleep 0.25
done

# Connect Left Channel (out_0 -> playback_FL or playback_1)
pw-link "GrandOrgueAudio:out_0" "${DEFAULT_SINK}:playback_FL" 2>/dev/null || \
pw-link "GrandOrgueAudio:out_0" "${DEFAULT_SINK}:playback_1" 2>/dev/null

# Connect Right Channel (out_1 -> playback_FR or playback_2)
pw-link "GrandOrgueAudio:out_1" "${DEFAULT_SINK}:playback_FR" 2>/dev/null || \
pw-link "GrandOrgueAudio:out_1" "${DEFAULT_SINK}:playback_2" 2>/dev/null

wait "$organ"
