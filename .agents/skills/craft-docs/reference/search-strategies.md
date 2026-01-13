# Search Strategies

Tiered approach for finding documents (fastest to slowest).

## Tier 1: Title Search (Fastest)

```bash
./scripts/craft-api.sh find-title "Q1 2025"    # Search titles
./scripts/craft-api.sh find-title "meeting"    # Partial match (case-insensitive)
```

**When:** Document name is known or partially known.

## Tier 2: Title Scanning

```bash
./scripts/craft-api.sh titles                  # List all titles (ID + Title)
./scripts/craft-api.sh titles | grep -i "project"
./scripts/craft-api.sh titles | grep -iE "meeting|notes"
```

**When:** Browsing, uncertain about exact title.

## Tier 3: Folder Browsing

```bash
./scripts/craft-api.sh folders                 # List all folders with doc counts
./scripts/craft-api.sh docs-in FOLDER_ID       # Documents in folder
```

**Locations:** `unsorted`, `trash`, `templates`, `daily_notes`

**When:** Documents organized by project/topic.

## Tier 4: Content Search (Slowest)

```bash
./scripts/craft-api.sh search "API docs"       # Basic search
./scripts/craft-api.sh search-regex "TODO.*urgent"  # Regex search
./scripts/craft-api.sh search-in DOC_ID "pattern"   # Within document
```

**When:** Looking for specific content, topic research.

## Date Filters

```bash
# Modified today
curl -s -H "$AUTH" "$BASE/documents?lastModifiedDateGte=today"

# Created this week
curl -s -H "$AUTH" "$BASE/documents?createdDateGte=2025-01-06"

# Daily notes for date range
curl -s -H "$AUTH" "$BASE/documents?location=daily_notes&dailyNoteDateGte=2025-01-01&dailyNoteDateLte=2025-01-31"
```

## Folder + Date Combined

```bash
curl -s -H "$AUTH" "$BASE/documents?folderIds=FOLDER_ID&lastModifiedDateGte=yesterday"
curl -s -H "$AUTH" "$BASE/documents/search?include=budget&folderIds=FOLDER_ID"
```

## Regex Patterns (RE2 Syntax)

| Pattern | Matches |
|---------|---------|
| `meeting.*notes` | "meeting notes", "meeting agenda notes" |
| `Q[1-4] 2025` | "Q1 2025", "Q2 2025", etc. |
| `\d{4}-\d{2}-\d{2}` | ISO dates |
| `@\w+` | Mentions like "@john" |
| `#\w+` | Tags like "#urgent" |
| `TODO\|FIXME` | Either TODO or FIXME |
| `(?i)important` | Case-insensitive |

## Search Tips

1. **Start narrow** - Title search before content search
2. **Use dates** - Filter by modification/creation date
3. **Know structure** - Folder browsing is fast when organized
4. **Combine** - `titles | grep` often faster than content search
5. **Cache folder IDs** - Save frequently-used IDs
