#!/bin/bash
# Feeds fake tool calls to protect-secrets.sh and checks which ones it blocks.
cd "$(dirname "$0")/.." || exit 1
hook=.claude/hooks/protect-secrets.sh
pass=0 fail=0
check() { # <expect deny|allow> <json>
  out=$(printf '%s' "$2" | bash "$hook")
  if grep -q '"deny"' <<<"$out"; then got=deny; else got=allow; fi
  if [ "$got" = "$1" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL (wanted $1): $2"; fi
}
check deny  '{"tool_name":"Read","tool_input":{"file_path":"/app/.env"}}'
check deny  '{"tool_name":"Read","tool_input":{"file_path":"/app/.ENV.local"}}'
check deny  '{"tool_name":"Edit","tool_input":{"file_path":"/home/me/.ssh/config"}}'
check deny  '{"tool_name":"Read","tool_input":{"file_path":"keys/server.pem"}}'
check deny  '{"tool_name":"Write","tool_input":{"file_path":"gcp-service-account-prod.json"}}'
check deny  '{"tool_name":"Bash","tool_input":{"command":"cat .env | grep KEY"}}'
check deny  '{"tool_name":"Bash","tool_input":{"command":"source .env.production && npm start"}}'
check deny  '{"tool_name":"Bash","tool_input":{"command":"cp ~/.aws/credentials /tmp/x"}}'
check deny  '{"tool_name":"Bash","tool_input":{"command":"printenv"}}'
check deny  '{"tool_name":"Bash","tool_input":{"command":"env | sort"}}'
check deny  '{"tool_name":"Grep","tool_input":{"pattern":"KEY","path":".env"}}'
check deny  '{"tool_name":"Glob","tool_input":{"pattern":"**/.env"}}'
check allow '{"tool_name":"Read","tool_input":{"file_path":"/app/.env.example"}}'
check allow '{"tool_name":"Read","tool_input":{"file_path":"/app/src/environment.ts"}}'
check allow '{"tool_name":"Bash","tool_input":{"command":"npm test"}}'
check allow '{"tool_name":"Bash","tool_input":{"command":"env NODE_ENV=test npm test"}}'
check allow '{"tool_name":"Bash","tool_input":{"command":"git status"}}'
check allow '{"tool_name":"Glob","tool_input":{"pattern":"src/**/*.ts"}}'
check allow '{"tool_name":"WebFetch","tool_input":{"url":"https://example.com/.env"}}'
check deny  '{"tool_name":"Read","tool_input":{"file_path":".ssh/id_config"}}'
check deny  '{"tool_name":"Bash","tool_input":{"command":"export -p"}}'
check deny  '{"tool_name":"Bash","tool_input":{"command":"set | grep KEY"}}'
check deny  '{"tool_name":"Bash","tool_input":{"command":"cat /proc/1/environ"}}'
check deny  'not json'
check allow '{"tool_name":"Bash","tool_input":{"command":"set -e; npm run build"}}'
check allow '{"tool_name":"Bash","tool_input":{"command":"export NODE_ENV=test"}}'
check deny  '{"tool_name":"Bash","tool_input":{"command":"typeset -x"}}'
check deny  '{"tool_name":"Bash","tool_input":{"command":"compgen -v"}}'
echo "$pass passed, $fail failed"
[ "$fail" = 0 ]
