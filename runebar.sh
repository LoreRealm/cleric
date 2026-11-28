# runebar.sh — cleric's rune progress bar (v2, the smooth caster).
#
# Sources of inspiration: Unicode partial-block fill bars (U+2588-258F,
# see mike42's 'Make better CLI progress bars with Unicode block characters')
# and braille-pattern spinner frames (cli-spinners style: ⠋⠙⠹⠸...).
#
# What it draws on a UTF-8 TTY:
#
#   ╭───────────────────────────────╮
#   │ ᛝ ᛟ ᚨ ᛉ ᛝ ᛟ ᚦ ─ casting: fs ████████████▒▒▒▒▒▒▒▒▒ 55% ⠶ │
#   ╰───────────────────────────────╯
#
# - Elder futhark runes fly past as each spell casts
# - Bar fill uses partial block glyphs so it advances smoothly, not in chunks
# - Shaded ▒ remainder; braille spinner cycles while a spell is in flight
# - Plain-ASCII fallback (no runes/partial blocks) for non-UTF locales and pipes
#
# Sourceable (cleric dispatcher) or standalone:
#
#   ./runebar.sh 7          # demo-cast a 7-step bar
#   source runebar.sh; rb_cast 3 7 "fs"

RB_BAR_WIDTH=24
RB_RUNES='ᛝ ᛟ ᚨ ᛉ ᚦ ᚱ ᚷ ᛉ ᛒ ᛘ ᛚ ᛜ'
RB_FRAMES='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
RB_BLOCKS='█▇▆▅▄▃▂▁'

# detect UTF-8-capable TTY once
if [[ -t 1 ]] && locale 2>/dev/null | grep -qi 'utf-8\|utf8'; then
    RB_FANCY=1
else
    RB_FANCY=0
fi

# rb_cast <done> <total> <label>
rb_cast() {
    local done=${1:-0} total=${2:-1} label=${3:-spell}
    (( total < 1 )) && total=1
    (( done > total )) && done=total
    local pct=$(( done * 100 / total ))
    local frame_i=$(( (done + $$) % ${#RB_FRAMES} ))
    local frame="${RB_FRAMES:$frame_i:1}"

    if (( RB_FANCY )); then
        # smooth partial-block fill: full blocks, one partial at the edge
        local exact done_blocks partial idx bar=""
        exact=$(( done * RB_BAR_WIDTH * 8 / total ))
        done_blocks=$(( exact / 8 ))
        partial=$(( exact % 8 ))
        local i
        for ((i=0; i<RB_BAR_WIDTH; i++)); do
            if (( i < done_blocks )); then bar+='█'
            elif (( i == done_blocks && partial > 0 )); then
                idx=$(( (8 - partial) ))
                bar+="${RB_BLOCKS:$idx:1}"
            else bar+='▒'
            fi
        done
        # rune trail: the most recently cast runes drift leftward
        local trail="" r
        local runes=($RB_RUNES)
        local nt=${#runes[@]}
        for ((i=0; i<5; i++)); do
            r=$(( (done + i * 3) % nt ))
            trail+="${runes[$r]} "
        done
        printf '%s casting: %-12s %s %3d%% %s\n' "$trail" "$label" "$bar" "$pct" "$frame"
    else
        # plain fallback
        local fill=$(( done * RB_BAR_WIDTH / total )) bar="" i
        for ((i=0; i<RB_BAR_WIDTH; i++)); do
            if (( i < fill )); then bar+='='; else bar+='-'; fi
        done
        printf '[%s] %3d%% %s\n' "$bar" "$pct" "$label"
    fi
}

# rb_finale <total> — end-of-scan flourish
rb_finale() {
    local total=${1:-1}
    if (( RB_FANCY )); then
        printf '\n%s\n' "ᛝ ᛟ ᚦ ᚱ ᛉ ᛒ    all $total runes cast    ᛒ ᛉ ᚱ ᚦ ᛟ ᛝ"
        printf 'the runes glow briefly, then dim. the incantation is spent.\n\n'
    else
        printf 'scan complete: %d spells cast\n' "$total"
    fi
}

# standalone demo
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    total=${1:-5}
    for ((d=1; d<=total; d++)); do
        rb_cast "$d" "$total" "spell-$d"
        sleep 0.4
    done
    rb_finale "$total"
fi
