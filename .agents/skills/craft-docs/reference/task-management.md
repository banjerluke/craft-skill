# Task Management

## Task Locations

- **Inbox** - Unscheduled tasks for triage
- **Daily Notes** - Tasks linked to specific dates
- **Documents** - Tasks embedded in any document
- **Logbook** - Completed/cancelled tasks (auto-populated)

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

| State | Description |
|-------|-------------|
| `todo` | Not started (default) |
| `done` | Completed |
| `canceled` | Cancelled/skipped |

## Date Fields

| Field | Description |
|-------|-------------|
| `scheduleDate` | When to work on the task |
| `deadlineDate` | Hard deadline (optional) |

Formats: `today`, `tomorrow`, `yesterday`, or ISO `2025-01-15`

## Advanced: Tasks in Documents

Create task in specific document (not inbox):

```bash
curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/tasks" \
  -d '{"tasks": [{"markdown": "Task text", "location": {"type": "document", "documentId": "DOC_ID"}}]}'
```

Get tasks from specific document:

```bash
curl -s -H "$AUTH" "$BASE/tasks?scope=document&documentId=DOC_ID"
```

## Advanced: Tasks in Daily Notes

```bash
curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/tasks" \
  -d '{"tasks": [{"markdown": "Task text", "location": {"type": "dailyNote", "date": "today"}}]}'
```

## Advanced: Deadlines

Add deadline when creating:

```bash
curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/tasks" \
  -d '{"tasks": [{"markdown": "Submit report", "taskInfo": {"scheduleDate": "2025-01-18", "deadlineDate": "2025-01-20"}, "location": {"type": "inbox"}}]}'
```

## Advanced: Repeating Tasks

### Flexible Repeat (adjusts to completion date)

```bash
curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/tasks" \
  -d '{"tasks": [{"markdown": "Daily standup", "taskInfo": {"scheduleDate": "today"}, "location": {"type": "inbox"}, "repeat": {"type": "flexible", "frequency": "daily", "interval": 1}}]}'
```

### Fixed Repeat (stays on schedule regardless of completion)

```bash
curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/tasks" \
  -d '{"tasks": [{"markdown": "Weekly review", "taskInfo": {"scheduleDate": "2025-01-17"}, "location": {"type": "inbox"}, "repeat": {"type": "fixed", "frequency": "weekly", "interval": 1}}]}'
```

### Repeat Options

| Frequency | Example |
|-----------|---------|
| `daily` | Every day, every 3 days (`interval: 3`) |
| `weekly` | Every week, bi-weekly (`interval: 2`) |
| `monthly` | Monthly on same day |
| `yearly` | Annual |

## Advanced: Reschedule/Move Tasks

```bash
# Reschedule
curl -s -X PUT -H "$AUTH" -H "Content-Type: application/json" "$BASE/tasks" \
  -d '{"tasksToUpdate": [{"id": "TASK_ID", "taskInfo": {"scheduleDate": "tomorrow"}}]}'

# Move to different document
curl -s -X PUT -H "$AUTH" -H "Content-Type: application/json" "$BASE/tasks" \
  -d '{"tasksToUpdate": [{"id": "TASK_ID", "location": {"type": "document", "documentId": "NEW_DOC_ID"}}]}'

# Move to inbox
curl -s -X PUT -H "$AUTH" -H "Content-Type: application/json" "$BASE/tasks" \
  -d '{"tasksToUpdate": [{"id": "TASK_ID", "location": {"type": "inbox"}}]}'
```

## Workflow Tips

1. **Use inbox for capture** - Quick capture without scheduling, triage later
2. **Schedule vs deadline** - Schedule = when to work, deadline = when due
3. **Flexible vs fixed repeats** - Flexible adjusts to completion, fixed stays on schedule
4. **Document tasks for context** - Keep project-related tasks in project docs
5. **Completing inbox tasks** - Auto-moves to logbook
