# Search Reference

## Date Filters (via curl)

```bash
# Modified today
curl -s -H "$AUTH" "$BASE/documents?lastModifiedDateGte=today"

# Created this week
curl -s -H "$AUTH" "$BASE/documents?createdDateGte=2025-01-06"

# Daily notes in range
curl -s -H "$AUTH" "$BASE/documents?location=daily_notes&dailyNoteDateGte=2025-01-01&dailyNoteDateLte=2025-01-31"

# Recent in folder
curl -s -H "$AUTH" "$BASE/documents?folderIds=FOLDER_ID&lastModifiedDateGte=yesterday"

# Search within folder
curl -s -H "$AUTH" "$BASE/documents/search?include=budget&folderIds=FOLDER_ID"
```

Date values: today, tomorrow, yesterday, YYYY-MM-DD

## RE2 Regex Patterns

| Pattern | Matches |
|---------|---------|
| `meeting.*notes` | "meeting notes", "meeting agenda notes" |
| `Q[1-4] 2025` | "Q1 2025", "Q2 2025", etc. |
| `\d{4}-\d{2}-\d{2}` | ISO dates |
| `@\w+` | Mentions (@john) |
| `#\w+` | Tags (#urgent) |
| `TODO\|FIXME` | Either TODO or FIXME |
| `(?i)important` | Case-insensitive |
