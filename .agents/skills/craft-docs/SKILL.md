---
name: craft-docs
description: This skill should be used when the user mentions Craft (docs.craft.do, s.craft.me URLs), asks to work with daily notes, documents, folders, collections, or tasks in Craft, or says phrases like "add to my Craft note", "search my Craft space", "what's due today", "create a task", "show my folders", "add a callout", or "create a collection".
---

# Craft Documents Skill

Interact with a Craft space via REST API to manage documents, blocks, folders, collections, and tasks.

## Configuration

**Base URL:** `https://connect.craft.do/links/ECn7LIp9TGs/api/v1`

Set the API key via environment variable or config file:

```bash
export CRAFT_API_KEY="your-api-key"
# Or: mkdir -p ~/.config/craft && echo "your-api-key" > ~/.config/craft/api-key
```

For curl commands in reference files, use these shorthands:
- `$AUTH` = `"Authorization: Bearer $CRAFT_API_KEY"`
- `$BASE` = the base URL above

## Helper Script

Located at `scripts/craft-api.sh`. Run `./scripts/craft-api.sh help` for full usage.

### Reading Data
```bash
./scripts/craft-api.sh folders              # List all folders
./scripts/craft-api.sh titles               # List all document titles
./scripts/craft-api.sh find-title "Q1"      # Search titles only
./scripts/craft-api.sh search "term"        # Search content across documents
./scripts/craft-api.sh search-regex "TODO.*" # Regex search
./scripts/craft-api.sh search-in DOC_ID "pattern"  # Search within document
./scripts/craft-api.sh docs-in FOLDER_ID    # List documents in folder
./scripts/craft-api.sh get BLOCK_ID         # Get block content (JSON)
./scripts/craft-api.sh get-md BLOCK_ID      # Get block content (Markdown)
./scripts/craft-api.sh daily today          # Get today's daily note
./scripts/craft-api.sh fetch URL            # Fetch from Craft URL
./scripts/craft-api.sh tasks active         # Get tasks by scope
./scripts/craft-api.sh collections          # List collections
./scripts/craft-api.sh collection-schema ID # Get collection schema
./scripts/craft-api.sh collection-items ID  # Get collection items
./scripts/craft-api.sh time                 # Get space timezone
```

### Writing Data
```bash
./scripts/craft-api.sh create-doc "Title"              # Create document
./scripts/craft-api.sh create-doc "Title" FOLDER_ID    # Create in folder
./scripts/craft-api.sh delete-doc DOC_ID               # Delete (move to trash)
./scripts/craft-api.sh insert DOC_ID "## Markdown"     # Insert content
./scripts/craft-api.sh insert-daily "- Note"           # Add to daily note
./scripts/craft-api.sh update BLOCK_ID "New content"   # Update block
./scripts/craft-api.sh delete-block BLOCK_ID           # Delete block
./scripts/craft-api.sh move-doc DOC_ID FOLDER_ID       # Move document
./scripts/craft-api.sh create-task "Task text"         # Create inbox task
./scripts/craft-api.sh create-task "Task" "tomorrow"   # With schedule date
./scripts/craft-api.sh complete-task TASK_ID           # Mark task done
./scripts/craft-api.sh add-item COL_ID '{"title":"X"}' # Add collection item
./scripts/craft-api.sh update-item COL_ID '{"id":"X","properties":{...}}'
./scripts/craft-api.sh delete-items COL_ID "id1,id2"   # Delete items
./scripts/craft-api.sh create-folder "Name"            # Create folder
```

## Quick Reference

### Document Discovery Strategy

1. **Title search first** (fastest): `find-title "keyword"`
2. **Scan all titles**: `titles | grep -i "keyword"`
3. **Browse by folder**: `folders` then `docs-in FOLDER_ID`
4. **Content search** (slower): `search "term"`

### Position Objects (for inserts/moves)

```json
{"position": "end", "pageId": "PAGE_ID"}
{"position": "start", "pageId": "PAGE_ID"}
{"position": "end", "date": "today"}
{"position": "before", "siblingId": "BLOCK_ID"}
{"position": "after", "siblingId": "BLOCK_ID"}
```

### Block Types

| Type | Key Fields |
|------|------------|
| `text` | markdown, textStyle, listStyle, decorations, color |
| `page` | markdown, textStyle (page/card), content |
| `code` | rawCode, language |
| `image` | url, altText, size |
| `table` | markdown (table syntax) |

### Task Scopes

| Scope | Description |
|-------|-------------|
| `active` | Due now (not completed) |
| `upcoming` | Scheduled for future |
| `inbox` | In task inbox |
| `logbook` | Completed/cancelled |

### Date Formats

Relative: `today`, `tomorrow`, `yesterday` | ISO: `2025-01-15`

## Common Operations

### Add to Daily Note

```bash
./scripts/craft-api.sh insert-daily "## Meeting Notes

- Discussed project timeline
- Action items below"
```

### Create Document with Content

```bash
DOC_ID=$(./scripts/craft-api.sh create-doc "Project Plan" | jq -r '.items[0].id')
./scripts/craft-api.sh insert "$DOC_ID" "## Overview

Project goals and timeline."
```

### Task Workflow

```bash
./scripts/craft-api.sh create-task "Review proposal" "tomorrow"
./scripts/craft-api.sh tasks active
./scripts/craft-api.sh complete-task "TASK_ID"
```

## Important Notes

1. **Production data** - Only make reversible changes
2. **Document ID = Root Block ID** - Use document IDs with block endpoints
3. **Verify operations** - Check responses for success
4. **Pipe to jq** - For readable JSON output

## Reference Files

For detailed documentation, consult:

- **`reference/api-reference.md`** - Complete API endpoint reference
- **`reference/workflows.md`** - URL resolution, composite workflows
- **`reference/search-strategies.md`** - Finding documents effectively
- **`reference/collections-guide.md`** - Working with collections (databases)
- **`reference/markdown-extensions.md`** - Callouts, highlights, block types
- **`reference/task-management.md`** - Task workflows, repeating tasks
