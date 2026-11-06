default:
    @just --list

# Serve the site locally with live reload
serve:
    zola serve

# Build the site into ./public
build:
    zola build
