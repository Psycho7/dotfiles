#!/bin/bash
# Remove the hook folders this repo used to deploy, but only once they are
# empty: rmdir refuses a folder that still holds a file, ours or anyone's.
rmdir "$HOME/.claude/hooks/lib" "$HOME/.claude/hooks" 2>/dev/null || true
