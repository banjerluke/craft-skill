# Search Strategies

## Tiered Approach (fastest → slowest)

### 1. Title Search
```bash
./scripts/craft-api.sh find-title "Q1 2025"
./scripts/craft-api.sh find-title "meeting"    # Partial, case-insensitive
```
Use when: Document name known or partially known

### 2. Title Scanning
```bash
./scripts/craft-api.sh titles                  # All titles (ID<tab>Title)
./scripts/craft-api.sh titles | grep -i "project"
./scripts/craft-api.sh titles | grep -iE "meeting|notes"
```
Use when: Browsing, uncertain about exact title

### 3. Folder Browsing
```bash
./scripts/craft-api.sh folders                 # All folders with counts
./scripts/craft-api.sh docs-in FOLDER_ID
```
Locations: unsorted, trash, templates, daily_notes

Use when: Documents organized by project/topic

### 4. Content Search
```bash
./scripts/craft-api.sh search "API docs"
./scripts/craft-api.sh search-regex "TODO.*urgent"
./scripts/craft-api.sh search-in DOC_ID "pattern"
```
Use when: Looking for specific content, topic research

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

## Search Tips

1. **Start narrow** - Title before content
2. **Use dates** - Filter by modified/created
3. **Know structure** - Folder browsing fast when organized
4. **Combine methods** - `titles | grep` often faster than content search
5. **Cache folder IDs** - Save frequently-used IDs
