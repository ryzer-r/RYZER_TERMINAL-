#!/data/data/com.termux/files/usr/bin/bash
# ============================================================
#  RYZER — Termux Instant Banner  (v4)
#  Run this INSIDE the Termux app with:  bash ryzer.sh
#  This is bash, NOT Python — never run with `python ryzer.sh`.
# ============================================================

export LC_ALL=C.UTF-8 2>/dev/null || export LC_ALL=en_US.UTF-8 2>/dev/null
export LANG="${LANG:-C.UTF-8}"

RESET='\033[0m'
BOLD='\033[1m'
DIM='\033[2m'
WHITE='\033[1;97m'
GREY='\033[38;5;244m'
GREEN='\033[38;5;46m'

CONFIG_DIR="$HOME/.config/ryzer"
CONFIG_FILE="$CONFIG_DIR/config"

hide_cursor() { printf '\033[?25l'; }
show_cursor() { printf '\033[?25h'; }
trap show_cursor EXIT

term_width() { tput cols 2>/dev/null || echo 50; }

center_line() {
    local text="$1"
    local width; width=$(term_width)
    local visible; visible=$(printf '%b' "$text" | sed -E 's/\x1b\[[0-9;]*m//g')
    local len=${#visible}
    local pad=$(( (width - len) / 2 ))
    (( pad < 0 )) && pad=0
    printf '%*s' "$pad" ''
    printf '%b\n' "$text"
}

# Character-safe gradient (avoids byte-slicing multibyte block glyphs).
# Pure bash integer math — no subprocess spawns per character, so this
# stays fast even on slower phone CPUs with long banners.
gradient_text() {
    local text="$1" c1=$2 c2=$3
    local -a chars=()
    local ch
    while IFS= read -r -n1 ch; do
        [[ -n "$ch" ]] && chars+=("$ch")
    done <<< "$text"
    local len=${#chars[@]}
    local out="" i code
    local span=$(( c2 - c1 ))
    local denom=$(( len > 1 ? len - 1 : 1 ))
    for (( i=0; i<len; i++ )); do
        ch="${chars[$i]}"
        if [[ "$ch" == " " ]]; then out+=" "; continue; fi
        # integer-scaled interpolation: c1 + span*i/denom
        code=$(( c1 + (span * i) / denom ))
        out+="\033[38;5;${code}m${ch}"
    done
    printf '%b\033[0m' "$out"
}

# ---------- Color style palette: name|start_code|end_code ----------
STYLES=(
    "cyan-magenta|51|201"
    "fire|196|226"
    "toxic-green|46|118"
    "ocean|21|51"
    "sunset|202|198"
    "gold|220|208"
    "violet|93|201"
    "ice|39|159"
    "hot-pink|198|213"
    "matrix|22|46"
    "royal|54|93"
    "candy|207|123"
)

style_names() {
    local s
    for s in "${STYLES[@]}"; do
        echo "${s%%|*}"
    done
}

get_style_colors() {
    local name="$1" s
    for s in "${STYLES[@]}"; do
        IFS='|' read -r n a b <<< "$s"
        if [[ "$n" == "$name" ]]; then
            echo "$a $b"
            return 0
        fi
    done
    echo "51 201"
}

random_style_name() {
    local n=${#STYLES[@]}
    local idx=$(( RANDOM % n ))
    IFS='|' read -r name _ _ <<< "${STYLES[$idx]}"
    echo "$name"
}

# ---------- Fixed-width 6x5 block font (verified equal-width glyphs) ----------
declare -A FONT
FONT[A]="  ██  |██████|██  ██|██  ██|██  ██"
FONT[B]="█████ |██  ██|█████ |██  ██|█████ "
FONT[C]=" █████|██    |██    |██    | █████"
FONT[D]="████  |██  ██|██  ██|██  ██|████  "
FONT[E]="██████|██    |████  |██    |██████"
FONT[F]="██████|██    |████  |██    |██    "
FONT[G]=" █████|██    |██ ███|██  ██| █████"
FONT[H]="██  ██|██  ██|██████|██  ██|██  ██"
FONT[I]="██████|  ██  |  ██  |  ██  |██████"
FONT[J]="   ███|    ██|    ██|██  ██| █████"
FONT[K]="██  ██|██ ██ |████  |██ ██ |██  ██"
FONT[L]="██    |██    |██    |██    |██████"
FONT[M]="██  ██|██████|██████|██  ██|██  ██"
FONT[N]="██  ██|███ ██|██████|██ ███|██  ██"
FONT[O]=" ████ |██  ██|██  ██|██  ██| ████ "
FONT[P]="█████ |██  ██|█████ |██    |██    "
FONT[Q]=" ████ |██  ██|██  ██|██ ██ | █████"
FONT[R]="█████ |██  ██|█████ |██ ██ |██  ██"
FONT[S]=" █████|██    | █████|    ██|█████ "
FONT[T]="██████|  ██  |  ██  |  ██  |  ██  "
FONT[U]="██  ██|██  ██|██  ██|██  ██| ████ "
FONT[V]="██  ██|██  ██|██  ██| ████ |  ██  "
FONT[W]="██  ██|██  ██|██████|██████|██  ██"
FONT[X]="██  ██| ████ |  ██  | ████ |██  ██"
FONT[Y]="██  ██| ████ |  ██  |  ██  |  ██  "
FONT[Z]="██████|   ██ |  ██  | ██   |██████"
FONT[0]=" ████ |██  ██|██  ██|██  ██| ████ "
FONT[1]="  ██  | ████ |  ██  |  ██  |██████"
FONT[2]="█████ |    ██| ████ |██    |██████"
FONT[3]="█████ |    ██| ████ |    ██|█████ "
FONT[4]="██  ██|██  ██|██████|    ██|    ██"
FONT[5]="██████|██    |█████ |    ██|█████ "
FONT[6]=" █████|██    |█████ |██  ██| ████ "
FONT[7]="██████|    ██|   ██ |  ██  |  ██  "
FONT[8]=" ████ |██  ██| ████ |██  ██| ████ "
FONT[9]=" ████ |██  ██| █████|    ██| ████ "
FONT[' ']="      |      |      |      |      "

# Builds 5 lines of ASCII art for the given (uppercased) text.
# Every glyph is exactly 6 columns wide, so alignment is guaranteed
# regardless of which letters are used.
build_banner_lines() {
    local text="$1"
    local -a rows=("" "" "" "" "")
    local i ch glyph
    for (( i=0; i<${#text}; i++ )); do
        ch="${text:$i:1}"
        glyph="${FONT[$ch]:-${FONT[' ']}}"
        IFS='|' read -r r0 r1 r2 r3 r4 <<< "$glyph"
        rows[0]+="${r0} "
        rows[1]+="${r1} "
        rows[2]+="${r2} "
        rows[3]+="${r3} "
        rows[4]+="${r4} "
    done
    printf '%s\n' "${rows[@]}"
}

SPIN=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')

loading_step() {
    local label="$1" duration="$2"
    local width=24 steps=14
    local sleep_time; sleep_time=$(awk "BEGIN{print $duration/$steps}")
    for ((i=0; i<=steps; i++)); do
        local filled=$(( i * width / steps ))
        local empty=$(( width - filled ))
        local pct=$(( i * 100 / steps ))
        local spin_frame=${SPIN[$((i % 10))]}
        local bar_filled bar_empty
        bar_filled=$(printf '█%.0s' $(seq 1 $filled) 2>/dev/null)
        bar_empty=$(printf '░%.0s' $(seq 1 $empty) 2>/dev/null)
        printf "\r  \033[38;5;45m%s\033[0m  \033[1;97m%-20s\033[0m [\033[38;5;51m%s\033[38;5;238m%s\033[0m] \033[38;5;226m%3d%%\033[0m" \
            "$spin_frame" "$label" "$bar_filled" "$bar_empty" "$pct"
        sleep "$sleep_time"
    done
    local full; full=$(printf '█%.0s' $(seq 1 $width))
    printf "\r  \033[38;5;46m✔\033[0m  \033[1;97m%-20s\033[0m [\033[38;5;51m%s\033[0m] \033[38;5;46m100%%\033[0m\n" "$label" "$full"
}

run_boot_animation() {
    clear
    echo
    center_line "${GREY}[${WHITE}INFO${GREY}]${RESET} Initializing environment"
    sleep 0.15
    center_line "${GREY}[${GREEN} OK ${GREY}]${RESET} Mounting Termux filesystem"
    sleep 0.15
    center_line "${GREY}[${GREEN} OK ${GREY}]${RESET} Verifying network interface"
    sleep 0.15
    echo
    loading_step "Loading core modules"   1.1
    loading_step "Syncing packages"       1.1
    loading_step "Preparing environment"  1.0
    loading_step "Finalizing setup"       0.9
    echo
    center_line "${GREEN}${BOLD}✔ All systems ready${RESET}"
    sleep 0.4
}

# ---------- First-run / --setup wizard ----------
run_setup() {
    clear
    center_line "${BOLD}$(gradient_text 'RYZER SETUP' 51 201)${RESET}"
    echo
    center_line "${WHITE}Choose your banner text.${RESET}"
    center_line "${GREY}(max 10 chars, letters/numbers only)${RESET}"
    echo
    printf '  > '
    read -r input_text
    input_text=$(echo "$input_text" | tr '[:lower:]' '[:upper:]' | tr -cd 'A-Z0-9 ' | cut -c1-10)
    [[ -z "$input_text" ]] && input_text="RYZER"

    echo
    center_line "${WHITE}Pick a color style:${RESET}"
    local i=1 names=()
    while IFS= read -r n; do
        names+=("$n")
        local ab a b
        ab=$(get_style_colors "$n")
        read -r a b <<< "$ab"
        center_line "  $i) $(gradient_text "$n" "$a" "$b")"
        i=$((i+1))
    done < <(style_names)
    center_line "  0) Random each time"
    echo
    printf '  > '
    read -r choice

    local chosen_style="random"
    if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= ${#names[@]} )); then
        chosen_style="${names[$((choice-1))]}"
    fi

    mkdir -p "$CONFIG_DIR"
    printf 'BANNER_TEXT="%s"\nCOLOR_STYLE="%s"\n' "$input_text" "$chosen_style" > "$CONFIG_FILE"

    echo
    center_line "${GREEN}Saved: \"${input_text}\" · style: ${chosen_style}${RESET}"
    center_line "${GREY}Run 'bash ryzer.sh --setup' anytime to change this.${RESET}"
    sleep 1
}

# ---------- Determine whether setup is needed ----------
NEED_SETUP=0
[[ ! -f "$CONFIG_FILE" ]] && NEED_SETUP=1
[[ "$1" == "--setup" ]] && NEED_SETUP=1

if (( NEED_SETUP )); then
    run_setup
fi

# Always load fresh from disk right before rendering — this is what
# makes --setup changes actually take effect on the very same run.
BANNER_TEXT="RYZER"
COLOR_STYLE="random"
# shellcheck disable=SC1090
source "$CONFIG_FILE"

if [[ "$COLOR_STYLE" == "random" ]]; then
    ACTIVE_STYLE=$(random_style_name)
else
    ACTIVE_STYLE="$COLOR_STYLE"
fi
read -r C1 C2 <<< "$(get_style_colors "$ACTIVE_STYLE")"

# ============================================================
#  BOOT ANIMATION, then INSTANT BANNER
# ============================================================
if (( ! NEED_SETUP )); then
    run_boot_animation
fi

clear
hide_cursor

mapfile -t ART < <(build_banner_lines "$BANNER_TEXT")

echo
for line in "${ART[@]}"; do
    center_line "$(gradient_text "$line" "$C1" "$C2")"
done
echo
center_line "${BOLD}${WHITE}R Y Z E R${RESET}"
center_line "${DIM}${GREY}to change the banner text press ctrl + r within 7 seconds${RESET}"
center_line "${DIM}${WHITE}— Termux Environment —${RESET}"

U=$(whoami 2>/dev/null || echo user)
H=$(hostname 2>/dev/null || echo termux)
center_line "${GREY}user:${RESET} ${WHITE}${U}${RESET}  ${GREY}host:${RESET} ${WHITE}${H}${RESET}"
echo
center_line "${GREY}style: ${ACTIVE_STYLE}  ·  status: ${GREEN}online${RESET}"
echo

show_cursor

# ---------- Ctrl+R change-banner window ----------
# Silent 7-second wait — no visible countdown, no moving text.
# Ctrl+R (byte 0x12) opens the wizard. Any other key, or the
# 7s elapsing with nothing pressed, just continues normally.
CTRL_R=$'\x12'
triggered=0
if IFS= read -r -s -n1 -t 7 key; then
    if [[ "$key" == "$CTRL_R" ]]; then
        triggered=1
    fi
fi

if (( triggered )); then
    run_setup
    # Re-render immediately with the new settings
    source "$CONFIG_FILE"
    if [[ "$COLOR_STYLE" == "random" ]]; then
        ACTIVE_STYLE=$(random_style_name)
    else
        ACTIVE_STYLE="$COLOR_STYLE"
    fi
    read -r C1 C2 <<< "$(get_style_colors "$ACTIVE_STYLE")"
    clear
    mapfile -t ART < <(build_banner_lines "$BANNER_TEXT")
    echo
    for line in "${ART[@]}"; do
        center_line "$(gradient_text "$line" "$C1" "$C2")"
    done
    echo
    center_line "${BOLD}${WHITE}R Y Z E R${RESET}"
    center_line "${DIM}${WHITE}— Termux Environment —${RESET}"
    center_line "${GREY}user:${RESET} ${WHITE}${U}${RESET}  ${GREY}host:${RESET} ${WHITE}${H}${RESET}"
    echo
    center_line "${GREY}style: ${ACTIVE_STYLE}  ·  status: ${GREEN}online${RESET}"
    echo
fi
