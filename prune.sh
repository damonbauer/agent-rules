#!/usr/bin/env bash
# Applies the skill and MCP half of the harness prune. Prints the plan; pass --apply to run it.
#   bash prune.sh [--apply]                        user-level changes
#   bash prune.sh [--apply] mobile|seo <project>   turn a pack's descriptions back on in one project
set -euo pipefail

apply=false
if [[ "${1:-}" == "--apply" ]]; then apply=true; shift; fi

remove=(pr animate animate-expo animation-vocabulary apple-design break-ui emil-design-eng)
mcps=(auth0 i18next-documentation context7 figma)
rare=(wizard diagnosing-bugs)
mobile=(
  argent-android-emulator-setup argent-create-e2e argent-device-interact argent-ios-device-interact
  argent-ios-device-setup argent-ios-simulator-setup argent-lens argent-macos-app-interact
  argent-metro-debugger argent-native-profiler argent-qa-e2e argent-react-native-app-workflow
  argent-react-native-optimization argent-react-native-profiler argent-screen-recording
  argent-screenshot-diff argent-settings-permissions argent-test-ui-flow argent-tv-interact
  eas-app-stores eas-observe eas-update eas-update-insights eas-workflows expo-animation
  expo-data-fetching expo-design-system expo-dev-client expo-native-ui expo-overview expo-router
  expo-ui expo-upgrade iphone-duo
)
seo=(
  ai-search-visibility brand-vs-nonbrand cannibalization change-impact content-decay ctr-leak
  html-report indexing-health local-seo-audit money-pages onsite rising-and-lost-queries seo-audit
  seo-report seo-setup striking-distance titles-and-descriptions traffic-drop
)

run() {
  printf '+ %s\n' "$*"
  if $apply; then "$@"; fi
}

# set_visibility <settings file> <value> <skill>...
set_visibility() {
  local file="$1" value="$2" current='{}' updated
  shift 2
  printf '+ set %s skills to "%s" in %s\n' "$#" "$value" "$file"
  $apply || return 0
  mkdir -p "$(dirname "$file")"
  if [[ -f "$file" ]]; then
    current="$(cat "$file")"
    cp "$file" "$file.before-prune-$(date +%s)"
  fi
  updated="$(jq --arg value "$value" '.skillOverrides += ($ARGS.positional | map({(.): $value}) | add)' --args "$@" <<<"$current")"
  printf '%s\n' "$updated" >"$file"
}

if (($#)); then
  project="${2:?usage: prune.sh [--apply] mobile|seo <project>}"
  [[ -d "$project" ]] || { echo "no such project: $project" >&2; exit 1; }
  case "$1" in
    mobile) pack=("${mobile[@]}") ;;
    seo) pack=("${seo[@]}") ;;
    *) echo "unknown pack: $1" >&2; exit 1 ;;
  esac
  set_visibility "$project/.claude/settings.local.json" on "${pack[@]}"
  exit 0
fi

run npx -y skills@1.13.1 remove "${remove[@]}" --global --yes

# "name-only" keeps a skill callable everywhere but drops its description from the listing.
set_visibility "$HOME/.claude/settings.json" name-only "${mobile[@]}" "${seo[@]}" "${rare[@]}"

for name in "${mcps[@]}"; do
  if jq -e --arg name "$name" '.mcpServers[$name]' "$HOME/.claude.json" >/dev/null; then
    run claude mcp remove "$name" --scope user
  fi
done

# The ctx7 CLI in AGENTS.md replaces this rule.
if [[ -f "$HOME/.claude/rules/context7.md" ]]; then
  run mv "$HOME/.claude/rules/context7.md" "$HOME/.claude/context7.md.before-prune"
fi

# Argent renamed these skills. A session hook restores the rule from the lean copy, so fix both.
for rule in "$HOME/.claude/argent-lean/argent.md" "$HOME/.claude/rules/argent.md"; do
  if [[ -f "$rule" ]]; then
    run perl -pi -e 's/argent-create-flow/argent-create-e2e/g; s/argent-qa-flows/argent-qa-e2e/g' "$rule"
  fi
done

if ! $apply; then echo "Dry run. Pass --apply to make these changes."; fi
