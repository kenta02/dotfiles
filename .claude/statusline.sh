#!/usr/bin/env bash
# Claude Code status line (Powerline style): repo > branch > model > context gauge
# Runs with WSL bash, Git Bash and macOS bash. This file is ASCII only; glyphs are written as UTF-8 bytes.

input=$(cat)

# jq: PATH first, then the winget install location (PATH may be stale)
JQ=$(command -v jq) ||
  JQ="$HOME/AppData/Local/Microsoft/WinGet/Packages/jqlang.jq_Microsoft.Winget.Source_8wekyb3d8bbwe/jq.exe"

# One jq call, three lines: model, directory, context percentage
{
  IFS= read -r model
  IFS= read -r dir
  IFS= read -r pct
} < <(printf '%s' "$input" | "$JQ" -r '
  def text: strings | gsub("[[:cntrl:]]"; "") | select(length > 0);
  def num: numbers // 0;
  (first((.model.display_name?, .model.id?) | text) // "?"),
  (first((.workspace.current_dir?, .cwd?) | text) // ""),
  (first(
     (.context_window.used_percentage? | numbers),
     (.context_window
      | select((.context_window_size? | numbers) > 0 and (.current_usage? | type) == "object")
      | ((.current_usage.input_tokens | num)
         + (.current_usage.cache_creation_input_tokens | num)
         + (.current_usage.cache_read_input_tokens | num))
        * 100 / .context_window_size)?
   ) | if . < 0 then 0 elif . > 100 then 100 else . end | round) // ""
' 2>/dev/null)

# jq.exe on Windows emits CRLF
model=${model%$'\r'}
dir=${dir%$'\r'}
pct=${pct%$'\r'}
model=${model:-?}
dir=${dir:-$PWD}
dir=${dir//\\//}

# Repository name and branch
root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)
name=${root:-${dir%/}}
name=${name##*/}
name=${name:-$dir}

branch='' oid='' changes=0
if [ -n "$root" ]; then
  while IFS= read -r line; do
    case $line in
      '# branch.oid '*)  oid=${line#'# branch.oid '} ;;
      '# branch.head '*) branch=${line#'# branch.head '} ;;
      '#'*) ;;
      ?*) changes=$((changes + 1)) ;;
    esac
  done < <(git -C "$dir" --no-optional-locks status --porcelain=v2 --branch 2>/dev/null)
  [ "$branch" = '(detached)' ] && branch="@${oid:0:7}"
fi

# Glyphs
SEP=$'\xee\x82\xb0'      # U+E0B0 powerline arrow
I_DIR=$'\xef\x81\xbb'    # U+F07B folder
I_BRANCH=$'\xee\x82\xa0' # U+E0A0 branch
I_MODEL=$'\xef\x8b\x9b'  # U+F2DB chip
I_CTX=$'\xef\x83\xa4'    # U+F0E4 gauge
FULL=$'\xe2\x96\x88'     # U+2588
LIGHT=$'\xe2\x96\x91'    # U+2591
DOT=$'\xe2\x97\x8f'      # U+25CF

out='' prev=''
# segment <bg 256color> <fg 256color> <text>
segment() {
  if [ -n "$prev" ]; then
    out+=$'\e['"38;5;${prev};48;5;$1m${SEP}"
  fi
  out+=$'\e['"38;5;$2;48;5;$1m $3 "
  prev=$1
}

segment 31 231 "$I_DIR $name"

if [ -n "$branch" ]; then
  if [ "$changes" -gt 0 ]; then
    segment 178 16 "$I_BRANCH $branch $DOT$changes"   # yellow: uncommitted changes
  else
    segment 71 16 "$I_BRANCH $branch"                 # green: clean
  fi
fi

segment 97 231 "$I_MODEL $model"

if [ -n "$pct" ]; then
  if   [ "$pct" -ge 80 ]; then color=196  # red
  elif [ "$pct" -ge 60 ]; then color=220  # yellow
  else color=82                           # green
  fi
  filled=$(((pct + 5) / 10))
  gauge=''
  for ((i = 0; i < 10; i++)); do
    if [ "$i" -lt "$filled" ]; then gauge+=$FULL; else gauge+=$LIGHT; fi
  done
  segment 236 "$color" "$I_CTX $gauge ${pct}%"
else
  gauge=''
  for ((i = 0; i < 10; i++)); do gauge+=$LIGHT; done
  segment 236 245 "$I_CTX $gauge --%"
fi

out+=$'\e['"0;38;5;${prev}m${SEP}"$'\e[0m'
printf '%s\n' "$out"
