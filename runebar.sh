# runebar.sh — cleric's rune progress bar.
#
# A tiny ASCII mage casts one rune per completed spell. Sourceable (used by
# the cleric dispatcher) or standalone for testing:
#
#   ./runebar.sh 7        # demo-cast a 7-step bar
#   source runebar.sh; rb_cast 3 7 "fs"
#
# Pure ASCII, no deps beyond bash printf. Falls back to a plain bar when
# stdout is not a TTY (cron/logs stay clean).

RB_GLYPH_FILLED='*'
RB_GLYPH_EMPTY='.'
RB_BAR_WIDTH=22

# rb_cast <done> <total> <label>
rb_cast() {
    local done=${1:-0} total=${2:-1} label=${3:-spell}
    (( total < 1 )) && total=1
    (( done > total )) && done=total
    local pct=$(( done * 100 / total ))
    local fill=$(( done * RB_BAR_WIDTH / total ))
    local i bar=""
    for ((i=0; i<RB_BAR_WIDTH; i++)); do
        if (( i < fill )); then bar+="$RB_GLYPH_FILLED"; else bar+="$RB_GLYPH_EMPTY"; fi
    done

    if [[ -t 1 ]]; then
        # caster frame wobbles with progress — leans harder into the cast
        local lean=$(( (done * 3 / (total>0?total:1)) % 3 ))
        case $lean in
            0) printf '        ,;;,
       ( oo )  casting: %-24s
        \__/    [%s] %3d%%\n' "$label" "$bar" "$pct" ;;
            1) printf '       ,;;,
      ( oo )   casting: %-24s
       \__/     [%s] %3d%%\n' "$label" "$bar" "$pct" ;;
            2) printf '        ,;;.
       ( oo )  casting: %-24s
        -^^-    [%s] %3d%%\n' "$label" "$bar" "$pct" ;;
        esac
    else
        printf '[%s] %3d%% %s\n' "$bar" "$pct" "$label"
    fi
}

# rb_finale <total> — end-of-scan flourish
rb_finale() {
    local total=${1:-1}
    if [[ -t 1 ]]; then
        printf '
   ,;;,           ,;;,
  ( oo ) ~spell~ ( oo )   all %d spells cast
   \__/           \__/    the runes are at rest\n\n' "$total"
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
