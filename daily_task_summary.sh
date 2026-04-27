#!/usr/bin/env bash
# Daily 8 AM task summary: reads Notion Todo List, sends DM to SP on Slack.
# Runs via cron: 0 8 * * * /home/user/claude-tasks/daily_task_summary.sh

set -euo pipefail

LOG_FILE="/home/user/claude-tasks/logs/daily_summary_$(date +%Y%m%d).log"
mkdir -p "$(dirname "$LOG_FILE")"

PROMPT='You are running the daily 8 AM task summary for SP (Shri Prasanna, Slack user ID U35PQPGBH).

Do the following steps in order:

1. Fetch the Notion Todo List database at https://www.notion.so/34f99b5d23618005bcb6ca0f646cdabc
   - Identify all tasks with Status = "Not started" or "In progress" (these are PENDING)
   - Identify all tasks with Status = "Done" (completed since last run)
   - Identify tasks whose Due date is tomorrow

2. Search Gmail (newer_than:1d) and Slack (to:<@U35PQPGBH> after yesterday) for any NEW action items
   addressed to SP, Prasanna, or Central B2B that are not yet in Notion.
   Create Notion tasks for any new items found (data_source_id: 34f99b5d-2361-80e6-a891-000b1e8e76a8).

3. Send a DM to Slack user U35PQPGBH with this structure:
   - Header: "Good morning SP 🌅 — Daily Task Summary (DATE)"
   - Section "✅ Completed Yesterday": list Done tasks (if any)
   - Section "🔴 Pending (carry-over)": list tasks still Not started or In progress
   - Section "📅 Due Tomorrow": list tasks due tomorrow
   - Section "🆕 New items added today": list any newly created tasks from step 2
   - Footer with link to Notion Todo List

Use today'"'"'s date for context. Today is '"$(date +%Y-%m-%d)"'.'

echo "[$(date)] Starting daily summary..." >> "$LOG_FILE"
claude --dangerously-skip-permissions -p "$PROMPT" >> "$LOG_FILE" 2>&1
echo "[$(date)] Done." >> "$LOG_FILE"
