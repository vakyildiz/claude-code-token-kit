#!/bin/bash
# Test ciktisini kirpar: tum cikti yerine yalnizca hatalar context'e girer.
# Kaynak: code.claude.com/docs/en/costs (resmi ornek, uyarlanmistir)
input=$(cat)
cmd=$(echo "$input" | jq -r '.tool_input.command')

pattern='^(npm test|npm run test|yarn test|pnpm test|pytest|go test|dotnet test)( [^;&|<>`$#\\[:cntrl:]]*)?$'
if [[ "$cmd" =~ $pattern ]]; then
  filtered_cmd="$cmd 2>&1 | grep -A 5 -E '(FAIL|ERROR|error:|AssertionError|✕)' | head -100"
  echo "$input" | jq --arg filtered "$filtered_cmd" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", updatedInput: (.tool_input + {command: $filtered})}}'
else
  echo "{}"
fi
