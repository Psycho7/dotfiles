#!/usr/bin/env fish
# Lists files left behind by Claude config this repo no longer ships.
# Nothing is deleted: a path may hold a local edit or an unrelated file.

set -l retired_paths \
    .claude/skills/mygo \
    .claude/agents/rikki.md \
    .claude/agents/anon.md \
    .claude/rules/coding-skill-marker.md \
    .claude/hooks/mygo-dispatch-guard.fish \
    .claude/hooks/mygo-subagent-context.fish \
    .claude/hooks/mygo-subagent-done.fish \
    .claude/hooks/mygo-subagent-resumed.fish \
    .claude/hooks/mygo-verification-gate.fish \
    .claude/hooks/lib/mygo-gate-state.fish \
    .claude/hooks/git-guard.fish \
    .claude/hooks/agent-type-guard.fish \
    .claude/hooks/coding-skill-guard.fish

set -l leftovers
for path in $retired_paths
    if test -e $HOME/$path
        set -a leftovers $HOME/$path
    end
end

if test (count $leftovers) -eq 0
    exit 0
end

echo "Retired Claude config is still present:" >&2
printf '  %s\n' $leftovers >&2
echo "Review it, then remove it with:" >&2
echo "  rm -r -- "(string escape -- $leftovers | string join ' ') >&2
