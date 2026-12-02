#!/bin/bash
# PreToolUse hook: stops Claude from reading, editing or printing secret files
# (.env files, private keys, credential JSON, .netrc, cloud config folders).
# It answers with a "deny" decision, so Claude sees the reason and carries on with something else.
# Needs jq. A guard rail, not a sandbox: keep real secrets out of the repo too.
set -u
set -f   # no filename globbing when splitting commands and patterns into words
in=$(cat)
deny() {
  jq -n --arg r "$1" '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny",
    permissionDecisionReason: ("protect-secrets: " + $r + " If you really need it, open it yourself.")}}'
  exit 0
}
# Fail closed: without jq the hook can't read the call, so it blocks it and says why.
command -v jq >/dev/null || { printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"protect-secrets: jq is not installed, so this hook cannot check tool calls. Install jq (brew install jq / apt install jq)."}}'; exit 0; }
jq -e . >/dev/null 2>&1 <<<"$in" || deny "could not read the tool call."

# File names and folders that count as secret. .env.example / .env.sample stay readable.
is_secret() {
  local p base
  p=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')   # works on the bash 3.2 that ships with macOS
  base=$(basename -- "$p")
  case "$base" in
    .env.example|.env.sample|.env.template) return 1 ;;
    .env|.env.*|*.pem|*.key|*.p12|*.pfx|id_rsa*|id_ed25519*|id_ecdsa*|.netrc|.npmrc|.pypirc) return 0 ;;
    credentials|credentials.json|*service-account*.json|secrets.json|secrets.yml|secrets.yaml) return 0 ;;
  esac
  case "$p" in .aws/*|*/.aws/*|.ssh/*|*/.ssh/*|.gnupg/*|*/.gnupg/*|.config/gcloud/*|*/.config/gcloud/*|.kube/config|*/.kube/config) return 0 ;; esac
  return 1
}

tool=$(jq -r '.tool_name // ""' <<<"$in")
case "$tool" in
  Read|Edit|Write|MultiEdit|NotebookEdit)
    p=$(jq -r '.tool_input.file_path // .tool_input.notebook_path // ""' <<<"$in")
    [ -n "$p" ] && is_secret "$p" && deny "$(basename -- "$p") looks like a secrets file." ;;
  Grep|Glob)
    for p in $(jq -r '[.tool_input.path?, .tool_input.pattern?, .tool_input.glob?] | .[] | select(type=="string")' <<<"$in"); do
      is_secret "$p" && deny "that search targets a secrets file."
    done ;;
  Bash)
    cmd=$(jq -r '.tool_input.command // ""' <<<"$in")
    # Any word in the command that names a secret file (cat .env, cp id_rsa, source .env.local ...).
    for w in $(tr '|;&<>()"'"'"'`' ' ' <<<"$cmd"); do
      is_secret "$w" && deny "the command touches $(basename -- "$w")."
    done
    # Commands that dump every environment variable (where API keys often live).
    grep -Eq '(^|[^[:alnum:]_])(printenv|env|set|export|export -p|declare|declare -p|declare -x|typeset|typeset -x|compgen -v)([[:space:]]*$|[[:space:]]*[|>;&])' <<<"$cmd" && deny "printing every environment variable can leak keys."
    grep -Eq '/proc/.*environ' <<<"$(tr -d '\\\"'"'"'' <<<"$cmd")" && deny "reading a process environment can leak keys." ;;
esac
exit 0
