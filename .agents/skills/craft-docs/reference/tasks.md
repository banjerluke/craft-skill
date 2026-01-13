# Task Management

## Task Locations

- **Inbox** - Unscheduled tasks for triage
- **Daily Notes** - Tasks linked to specific dates
- **Documents** - Tasks embedded in any document
- **Logbook** - Completed/cancelled (auto-populated)

## Script Commands

```bash
# Read
./scripts/craft-api.sh tasks active      # Due now, not completed
./scripts/craft-api.sh tasks upcoming    # Scheduled for future
./scripts/craft-api.sh tasks inbox       # Unscheduled
./scripts/craft-api.sh tasks logbook     # Completed/cancelled

# Write
./scripts/craft-api.sh create-task "Task text" [schedule_date]
./scripts/craft-api.sh complete-task TASK_ID
./scripts/craft-api.sh cancel-task TASK_ID
./scripts/craft-api.sh delete-task TASK_ID
```

## Task States

- `todo` - Not started (default)
- `done` - Completed
- `canceled` - Cancelled/skipped

## Date Fields

- `scheduleDate` - When to work on task
- `deadlineDate` - Hard deadline (optional)

Values: today, tomorrow, yesterday, YYYY-MM-DD

## Advanced: Task Locations

**In specific document:**
```bash
curl -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/tasks" \
  -d '{"tasks":[{"markdown":"Task","location":{"type":"document","documentId":"DOC_ID"}}]}'
```

**In daily note:**
```bash
curl -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/tasks" \
  -d '{"tasks":[{"markdown":"Task","location":{"type":"dailyNote","date":"today"}}]}'
```

**Get tasks from document:**
```bash
curl -s -H "$AUTH" "$BASE/tasks?scope=document&documentId=DOC_ID"
```

## Advanced: Deadlines

```bash
curl -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/tasks" \
  -d '{"tasks":[{"markdown":"Submit report","taskInfo":{"scheduleDate":"2025-01-18","deadlineDate":"2025-01-20"},"location":{"type":"inbox"}}]}'
```

## Advanced: Repeating Tasks

**Flexible repeat** (adjusts to completion date):
```bash
curl -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/tasks" \
  -d '{"tasks":[{"markdown":"Daily standup","taskInfo":{"scheduleDate":"today"},"location":{"type":"inbox"},"repeat":{"type":"flexible","frequency":"daily","interval":1}}]}'
```

**Fixed repeat** (stays on schedule):
```bash
curl -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/tasks" \
  -d '{"tasks":[{"markdown":"Weekly review","taskInfo":{"scheduleDate":"2025-01-17"},"location":{"type":"inbox"},"repeat":{"type":"fixed","frequency":"weekly","interval":1}}]}'
```

Frequencies: daily, weekly, monthly, yearly
Interval: 1 (every), 2 (every other), 3, etc.

## Advanced: Reschedule/Move

```bash
# Reschedule
curl -X PUT -H "$AUTH" -H "Content-Type: application/json" "$BASE/tasks" \
  -d '{"tasksToUpdate":[{"id":"TASK_ID","taskInfo":{"scheduleDate":"tomorrow"}}]}'

# Move to different document
curl -X PUT -H "$AUTH" -H "Content-Type: application/json" "$BASE/tasks" \
  -d '{"tasksToUpdate":[{"id":"TASK_ID","location":{"type":"document","documentId":"NEW_DOC"}}]}'

# Move to inbox
curl -X PUT -H "$AUTH" -H "Content-Type: application/json" "$BASE/tasks" \
  -d '{"tasksToUpdate":[{"id":"TASK_ID","location":{"type":"inbox"}}]}'
```

## Tips

1. **Inbox for capture** - Quick capture, triage later
2. **Schedule vs deadline** - Schedule = when to work, deadline = when due
3. **Flexible vs fixed** - Flexible adjusts to completion, fixed stays on schedule
4. **Document tasks** - Keep project tasks in project docs
5. **Completing inbox** - Auto-moves to logbook
