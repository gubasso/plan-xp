# shellcheck shell=bash
: 'desc: the renderers every panel draws through: sparkline, hbar, vbar, halfblock, join'

# Numbers in, glyphs out. No renderer here knows what a lane is, which is what
# makes each one testable without a record — and what stops a panel from growing
# a private idea of what a bar means.
#
# Every renderer reads its data on stdin and writes to stdout, so a caller
# composes them with a pipe and a case exercises one alone.
#
# Padding is by character count, which is correct exactly while labels are ASCII
# and glyphs are Block Elements. Both hold here by construction: the Block
# Elements are all display-width 1, and a label wider than ASCII would need a
# layout engine rather than a wider format string.

PLAN_RENDER_SPARK='▁ ▂ ▃ ▄ ▅ ▆ ▇ █'
PLAN_RENDER_EIGHTH='▏ ▎ ▍ ▌ ▋ ▊ ▉ █'
PLAN_RENDER_SPARK_ASCII='_ . - ~ = + * #'
PLAN_RENDER_EIGHTH_ASCII='| | : : + + = #'

# A series to one line of eighth-blocks, scaled min to max.
#
# A flat series renders at mid-height. It has no shape, and drawing it empty or
# full would assert a low or a high that the numbers do not contain.
plan::render::sparkline() { # sparkline [--plain] < series
  local glyphs="$PLAN_RENDER_SPARK"
  [ "${1:-}" != --plain ] || glyphs="$PLAN_RENDER_SPARK_ASCII"

  awk -v glyphs="$glyphs" '
    { for (i = 1; i <= NF; i++) v[++n] = $i + 0 }
    END {
      if (n == 0) exit 0
      split(glyphs, g, " ")
      min = max = v[1]
      for (i = 2; i <= n; i++) { if (v[i] < min) min = v[i]; if (v[i] > max) max = v[i] }
      span = max - min
      out = ""
      for (i = 1; i <= n; i++) {
        idx = (span == 0) ? 4 : int((v[i] - min) / span * 7 + 0.5) + 1
        out = out g[idx]
      }
      print out
    }
  '
}

# One row per line of `label<TAB>value<TAB>total`, as a bar at eighth-cell
# resolution. Eighths are the whole point: a whole-cell bar rounds three
# elevenths to a quarter or a third, and both are lies a reader cannot detect.
plan::render::hbar() { # hbar [--width N] [--plain] < label TAB value TAB total
  local width=24 glyphs="$PLAN_RENDER_EIGHTH" full='█' empty='·'
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --width)
        width="$2"
        shift 2
        ;;
      --plain)
        glyphs="$PLAN_RENDER_EIGHTH_ASCII"
        full='#'
        empty='.'
        shift
        ;;
      *) return 2 ;;
    esac
  done

  awk -F'\t' -v width="$width" -v glyphs="$glyphs" -v full="$full" -v empty="$empty" '
    function repeat(s, k,   out) { out = ""; while (k-- > 0) out = out s; return out }
    {
      split(glyphs, g, " ")
      label = $1; value = $2 + 0; total = $3 + 0
      eighths = (total <= 0) ? 0 : int(value / total * width * 8 + 0.5)
      if (eighths > width * 8) eighths = width * 8
      whole = int(eighths / 8)
      rem = eighths % 8
      bar = repeat(full, whole) (rem > 0 ? g[rem] : "")
      bar = bar repeat(empty, width - whole - (rem > 0 ? 1 : 0))
      printf "  %s  %s  %d/%d\n", label, bar, value, total
    }
  '
}

# A column chart. Eight levels fit in one text row, so anything taller stacks
# rows — the alternative is quantising the data to whatever one row can hold.
plan::render::vbar() { # vbar [--height N] [--plain] < label TAB value
  local height=4 glyphs="$PLAN_RENDER_SPARK" full='█' blank=' '
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --height)
        height="$2"
        shift 2
        ;;
      --plain)
        glyphs="$PLAN_RENDER_SPARK_ASCII"
        full='#'
        shift
        ;;
      *) return 2 ;;
    esac
  done

  awk -F'\t' -v height="$height" -v glyphs="$glyphs" -v full="$full" -v blank="$blank" '
    { label[++n] = $1; value[n] = $2 + 0; if (value[n] > max) max = value[n] }
    END {
      if (n == 0) exit 0
      split(glyphs, g, " ")
      for (row = height; row >= 1; row--) {
        line = ""
        for (i = 1; i <= n; i++) {
          eighths = (max <= 0) ? 0 : int(value[i] / max * height * 8 + 0.5)
          below = (row - 1) * 8
          cell = eighths - below
          if (cell >= 8) line = line full
          else if (cell <= 0) line = line blank
          else line = line g[cell]
        }
        print line
      }
      line = ""
      for (i = 1; i <= n; i++) line = line substr(label[i], 1, 1)
      print line
    }
  '
}

# Two data rows per text row: `▀` takes a foreground colour for the upper half
# and a background colour for the lower.
#
# Strip the escapes and every row is an identical `▀`, so this is reserved for a
# panel read as a continuous field. A caller that renders rows meant to be read
# one at a time is asking for a chart nobody can pipe.
plan::render::halfblock() { # halfblock < row of levels per line
  awk '
    function sgr(level,   c) { c = 232 + (level > 23 ? 23 : (level < 0 ? 0 : level)); return c }
    { for (i = 1; i <= NF; i++) cell[NR, i] = $i + 0; width[NR] = NF; rows = NR }
    END {
      for (r = 1; r <= rows; r += 2) {
        line = ""
        n = width[r] > width[r + 1] ? width[r] : width[r + 1]
        for (i = 1; i <= n; i++) {
          upper = ((r, i) in cell) ? cell[r, i] : 0
          lower = ((r + 1, i) in cell) ? cell[r + 1, i] : 0
          line = line sprintf("\033[38;5;%dm\033[48;5;%dm▀", sgr(upper), sgr(lower))
        }
        print line "\033[0m"
      }
    }
  '
}

# Side-by-side columns when `gum` is present, stacked sections otherwise. The
# choice is made once, here, so no panel repeats it and no panel's content
# depends on which branch ran.
plan::render::join() { # join <file>...
  local file
  local -a sections=()
  for file in "$@"; do
    sections+=("$(cat -- "$file")")
  done
  [ "${#sections[@]}" -gt 0 ] || return 0

  if command -v gum >/dev/null 2>&1; then
    gum join --horizontal "${sections[@]}" && return 0
  fi
  printf '%s\n' "${sections[@]}"
}

# JSON string escaping, by hand, because a consumer of a payload cannot be asked
# to install a tool to receive one. The set is JSON's own: the two structural
# characters and the control characters a record can actually carry. More than
# one verb emits a machine format, so this lives here rather than inside
# whichever one needed it first.
plan::render::json_escape() { # json_escape <string>
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  s="${s//$'\t'/\\t}"
  s="${s//$'\n'/\\n}"
  s="${s//$'\r'/\\r}"
  printf '%s' "$s"
}
