default:
    @just --list

# Build the CV pdf from cv/cv.tex into static/assets
cv:
    mkdir -p .cache/cv
    cd cv && SOURCE_DATE_EPOCH=0 xelatex -interaction=nonstopmode -halt-on-error -output-directory=../.cache/cv cv.tex
    mkdir -p static/assets
    cp .cache/cv/cv.pdf static/assets/SHB_CV.pdf

# Serve the site locally with live reload; rebuilds the CV when cv/ changes
serve: cv
    #!/usr/bin/env bash
    set -euo pipefail
    watchexec --watch cv --exts tex --no-vcs-ignore -- just cv &
    watcher=$!
    trap 'kill $watcher 2>/dev/null || true' EXIT
    zola serve

# Build the site (including the CV) into ./public
build: cv
    zola build
