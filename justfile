default:
    @just --list

# Build the CV: public pdf (no address/phone) into static/assets, and a private
# pdf with ADDRESS/PHONE from .env into private/ (gitignored). Logs in .cache/cv/
cv:
    #!/usr/bin/env bash
    set -uo pipefail
    mkdir -p .cache/cv static/assets private
    build() { # name, preamble, dest
      if (cd cv && SOURCE_DATE_EPOCH=0 xelatex -interaction=nonstopmode -halt-on-error \
            -jobname="$1" -output-directory=../.cache/cv "$2\input{cv.tex}") > ".cache/cv/$1.log" 2>&1; then
        cp ".cache/cv/$1.pdf" "$3"
        pages=$(grep -o '([0-9]* pages\?)' ".cache/cv/$1.log" | tail -1 | tr -d '()')
        printf '  %-5s  built %s, %s\n' cv "$1" "${pages:-ok}"
      else
        printf '  %-5s  %s FAILED (full log: .cache/cv/%s.log)\n' cv "$1" "$1"
        grep -E -A4 '^!' ".cache/cv/$1.log" | sed 's/^/         /' | head -20
        return 1
      fi
    }
    build cv "" static/assets/SHB_CV.pdf || exit 1
    if [ -f .env ]; then
      set -a; . ./.env; set +a
      build cv-private "\def\cvaddress{${ADDRESS:?ADDRESS missing in .env}}\def\cvphone{${PHONE:?PHONE missing in .env}}" private/SHB_CV.pdf || exit 1
    else
      printf '  %-5s  no .env, skipped private build\n' cv
    fi

# Serve the site locally with live reload; rebuilds the CV when cv/ changes
serve:
    #!/usr/bin/env bash
    set -uo pipefail
    # First free port from 1111 up (another dev server may already hold 1111)
    port=${PORT:-1111}
    while (exec 3<>/dev/tcp/127.0.0.1/$port) 2>/dev/null; do port=$((port+1)); done
    echo
    just cv || true
    # Rebuild the CV whenever a .tex file changes (quiet; `just cv` prints one line)
    watchexec --quiet --postpone --watch cv --exts tex --no-vcs-ignore -- just cv &
    watcher=$!
    trap 'kill $watcher 2>/dev/null || true' EXIT
    trap 'exit 0' INT TERM
    # Reformat zola's chatter into the same "  label  message" style
    zola serve --port "$port" 2>&1 | awk -v port="$port" '
      function out(l, m) { printf "  %-5s  %s\n", l, m; fflush() }
      /^Web server is available at/ { out("site", "http://127.0.0.1:" port); out("", "ctrl-c to stop"); next }
      /^Done in/                    { sub(/^Done in /, ""); sub(/\.$/, ""); out("site", (seen++ ? "rebuilt in " : "built in ") $0); next }
      /^Change detected/            { next }
      /^(Building site|-> Creating|Listening for changes|Press Ctrl\+C)/ { next }
      /^-> (Static file|Template|Sass|Content|Config)[^ ]* ?(file )?changed/ { n=split($0, a, "/"); out("site", "changed: " a[n]); next }
      /^Reloading/                  { next }
      /^$/                          { next }
      { out("site", $0) }
    '

# Build the site (including the CV) into ./public
build: cv
    zola build
