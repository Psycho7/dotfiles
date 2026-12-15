#!/bin/bash
# One-time removal of settings this repo used to write to ~/.claude/settings.json.
# chezmoi runs it once per machine, so an entry added back by hand afterwards
# stays. For a later retirement add a new script: editing this one reruns it.

settings="$HOME/.claude/settings.json"

if [ ! -f "$settings" ]; then
    exit 0
fi

retired_allow='[
  "Bash(git checkout:*)",
  "Bash(dotnet add:*)",
  "Bash(dotnet tool:*)"
]'

# Hook scripts this repo used to deploy to ~/.claude/hooks.
retired_hooks='[
  "dispatch-guard.fish",
  "subagent-context.fish",
  "subagent-done.fish",
  "subagent-resumed.fish",
  "verification-gate.fish",
  "mygo-dispatch-guard.fish",
  "mygo-subagent-context.fish",
  "mygo-subagent-done.fish",
  "mygo-subagent-resumed.fish",
  "mygo-verification-gate.fish"
]'

updated=$(jq --argjson allow "$retired_allow" --argjson hooks "$retired_hooks" '
  # Matches only a command under ~/.claude/hooks, so a hook of the same name
  # kept elsewhere is left alone.
  def is_retired_hook:
    (.command? | strings | sub("\"$"; "")) as $command |
    any($hooks[]; . as $name | $command | endswith("/.claude/hooks/" + $name));

  def drop_retired_hooks:
    with_entries(.value |= map(
      if .hooks == null then .
      else (.hooks |= map(select(is_retired_hook | not))) | select(.hooks | length > 0)
      end))
    | with_entries(select(.value | length > 0));

  del(.env.DISABLE_AUTOUPDATER) |
  if .permissions.allow then .permissions.allow -= $allow else . end |
  if .hooks then .hooks |= drop_retired_hooks else . end
' "$settings") || exit 1

printf '%s\n' "$updated" > "$settings"
