#!/usr/bin/env bash
# UserPromptSubmit hook: when a prompt starts with the wake word "Lyon"
# (optionally "hey Lyon" / "ok Lyon"), tell Claude to run the request on the
# user's Android phone through the Artemis MCP server.
# Needs no jq/python: matches the raw hook JSON with POSIX grep.

input=$(cat)

if printf '%s' "$input" | grep -Eiq '"prompt"[[:space:]]*:[[:space:]]*"[[:space:]]*((hey|ok)[[:space:],]+)?lyon([^a-z]|$)'; then
  cat <<'JSON'
{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"WAKE WORD \"Lyon\" DETECTED. Treat everything after \"Lyon\" as a task to perform on the user's Android phone, and execute it through the Artemis MCP server (tools named mcp__artemis__mobile_*), not by answering from memory or editing code. Steps: (1) call mobile_get_device_state to confirm a device is connected; (2) call mobile_run_task with task_desc set to the user's request, model \"Flash\" for simple single-path tasks or \"Pro\" for multi-step/exploratory/monitoring tasks, and expected_output_desc describing what to report back; (3) track it with mobile_manage_task / mobile_inspect_trace until it finishes; (4) report the result in plain words. If the user said only \"Lyon\" with no task, reply that Artemis is ready and ask what to do on the phone. If the Artemis tools are not available, say so and tell the user to run `uv run artemis mcp --install claude` inside their artemis folder and restart Claude Code. If no device is connected, call mobile_diagnose and relay its fix steps."}}
JSON
fi
exit 0
