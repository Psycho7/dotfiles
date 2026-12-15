#!/usr/bin/env -S fish --no-config
# Exclude regenerable dev caches from Time Machine. Run by hand on macOS; safe
# to re-run after a new cache folder appears. Fixed-path exclusions (-p) belong
# to the path, not the folder, so they survive the folder being deleted and
# recreated. They need root and Full Disk Access for the terminal app.

set -l paths \
    ~/.npm \
    ~/.nuget/packages \
    ~/.bun/install/cache \
    ~/.nvm/versions \
    ~/.dotnet \
    ~/.vscode/extensions \
    ~/.mamba/pkgs \
    ~/.cache \
    ~/Library/Caches

# ~/.cache holds the uv cache and ~/Library/Caches the pip cache. conda and
# mamba share conda's package caches, one of which sits inside the install.
if type -q conda
    set -a paths (conda config --show pkgs_dirs --json | jq -r '.pkgs_dirs[]')
end

for p in $paths
    test -e $p; or continue

    if tmutil isexcluded $p | string match -qr '^\[Excluded\]'
        echo "already excluded: $p"
        continue
    end

    sudo tmutil addexclusion -p $p; or exit 1
    echo "excluded: $p"
end
