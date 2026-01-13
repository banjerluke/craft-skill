# Craft API Workflows

Composite workflows using script commands. See other reference files for detailed API coverage.

## URL Resolution

Craft uses different URL formats. The `fetch` command handles resolution automatically:

```bash
./scripts/craft-api.sh fetch https://s.craft.me/oCH4wJwxPRgtCO      # Short URL
./scripts/craft-api.sh fetch "https://docs.craft.do/editor/d/..."   # Editor URL
./scripts/craft-api.sh fetch BLOCK_ID                               # Direct ID
```

### Manual URL Resolution (if needed)

```bash
# 1. Resolve short URL to get redirect
REDIRECT_URL=$(curl -s -I -o /dev/null -w '%{redirect_url}' "https://s.craft.me/SHORT_ID")

# 2. Extract web document ID from path
WEB_DOC_ID=$(echo "$REDIRECT_URL" | sed -E 's|.*/d/[^/]+/([^/?]+).*|\1|')

# 3. Find API document ID by matching clickableLink
API_DOC_ID=$(curl -s -H "$AUTH" "$BASE/documents?fetchMetadata=true" | \
  jq -r ".items[] | select(.clickableLink | test(\"$WEB_DOC_ID\"; \"i\")) | .id" | head -1)
```

**Note:** Short URLs only work for documents within the connected space.

## Document Workflows

### Create Document with Content

```bash
DOC_ID=$(./scripts/craft-api.sh create-doc "Project Plan" | jq -r '.items[0].id')
./scripts/craft-api.sh insert "$DOC_ID" "## Overview

Project goals and timeline.

## Milestones

- Milestone 1
- Milestone 2"
```

### Create in Folder

```bash
# Find folder ID first
./scripts/craft-api.sh folders

# Create document in folder
./scripts/craft-api.sh create-doc "Meeting Notes" "FOLDER_ID"
```

### Restore from Trash

```bash
# List trash
./scripts/craft-api.sh documents trash

# Restore to unsorted
./scripts/craft-api.sh move-doc-unsorted "DOC_ID"

# Or restore to specific folder
./scripts/craft-api.sh move-doc "DOC_ID" "FOLDER_ID"
```

## Daily Note Workflows

### Add to Today's Note

```bash
./scripts/craft-api.sh insert-daily "## Meeting Notes

- Discussed project timeline
- Action items assigned"
```

### Link Document to Daily Note

```bash
DOC_ID=$(./scripts/craft-api.sh create-doc "Meeting: Kickoff" | jq -r '.items[0].id')
./scripts/craft-api.sh insert-daily "- [Meeting: Kickoff](block://$DOC_ID)"
```

### Get Recent Daily Notes

```bash
./scripts/craft-api.sh documents daily_notes
```

## Block Operations

### Insert at Specific Position

For positions other than end-of-document, use curl directly:

```bash
# At start of document
curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/blocks" \
  -d '{"markdown": "**Notice**", "position": {"position": "start", "pageId": "DOC_ID"}}'

# Before/after specific block
curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/blocks" \
  -d '{"markdown": "Inserted text", "position": {"position": "after", "siblingId": "BLOCK_ID"}}'
```

### Move Blocks Between Documents

```bash
curl -s -X PUT -H "$AUTH" -H "Content-Type: application/json" "$BASE/blocks/move" \
  -d '{"blockIds": ["BLOCK_ID"], "position": {"position": "end", "pageId": "TARGET_DOC_ID"}}'
```

## Folder Workflows

### Create Folder Hierarchy

```bash
PARENT=$(./scripts/craft-api.sh create-folder "Projects" | jq -r '.items[0].id')
./scripts/craft-api.sh create-folder "Active" "$PARENT"
./scripts/craft-api.sh create-folder "Archived" "$PARENT"
```

## Meeting Notes Template

```bash
# Create meeting document
DOC_ID=$(./scripts/craft-api.sh create-doc "Meeting: Topic $(date +%Y-%m-%d)" | jq -r '.items[0].id')

# Add structure
./scripts/craft-api.sh insert "$DOC_ID" "## Attendees

-

## Agenda

1.

## Notes

## Action Items"

# Link in daily note
./scripts/craft-api.sh insert-daily "- [Meeting: Topic](block://$DOC_ID)"

# Create follow-up task
./scripts/craft-api.sh create-task "Follow up on meeting action items" "tomorrow"
```

## Timezone

Get space timezone for date calculations:

```bash
./scripts/craft-api.sh time
# Returns: spaceTimezone, spaceTime, utcTime
```
