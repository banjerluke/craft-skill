---
name: craft-docs
description: This skill should be used when the user mentions Craft, craft.do URLs, or asks to "find document", "search notes", "add to daily note", "create task", "check tasks", "what's due", "show folders", "create document", "update block", "search Craft", "add to collection", "organize documents", "meeting notes", "show recent", "move document", "add callout", "create collection", or work with their knowledge base, task lists, or meeting notes in Craft.
---

# Craft Docs API

Manage documents, blocks, folders, tasks, and collections in a Craft space.

**Base URL:** `https://connect.craft.do/links/ECn7LIp9TGs/api/v1`

## Script Interface

Primary interface: `scripts/craft-api.sh`. Run with `help` for full usage.

### Reading Data
```
folders                    List all folders with doc counts
titles                     All doc titles (ID<tab>Title format)
find-title "term"          Search titles (fast)
docs-in FOLDER_ID          Documents in specific folder
get ID                     Block content as JSON
get-md ID                  Block content as markdown
daily [date]               Daily note (today, tomorrow, YYYY-MM-DD)
search "term"              Full-text search across docs
search-regex "pattern"     RE2 regex search
search-in DOC_ID "pat"     Search within single document
fetch URL                  Resolve s.craft.me or docs.craft.do URL
tasks SCOPE                Get tasks (active, upcoming, inbox, logbook)
collections                List all collections
collection-schema ID       Get collection schema
collection-items ID        Get items from collection
time                       Space timezone info
```

### Writing Data
```
create-doc "Title" [FOLDER_ID]      Create document
insert DOC_ID "markdown"            Add content to end of doc
insert-daily "markdown" [date]      Add to daily note
update BLOCK_ID "markdown"          Update block content
delete-block BLOCK_ID               Remove block
delete-doc DOC_ID                   Move to trash
move-doc DOC_ID FOLDER_ID           Move to folder
move-doc-unsorted DOC_ID            Move to unsorted
create-task "text" [schedule_date]  Create inbox task
complete-task TASK_ID               Mark done
cancel-task TASK_ID                 Mark cancelled
delete-task TASK_ID                 Delete task
add-item COL_ID '{"title":"X"}'     Add collection item
update-item COL_ID '{"id":...}'     Update collection item
delete-items COL_ID "id1,id2"       Delete collection items
create-folder "Name" [PARENT_ID]    Create folder
```

## Document Discovery

Order by speed (use earliest sufficient method):

1. **Title search:** `find-title "keyword"` - Fastest, searches doc titles
2. **Scan titles:** `titles | grep -i "term"` - Browse all titles
3. **Folder browse:** `folders` then `docs-in FOLDER_ID`
4. **Content search:** `search "term"` - Slowest, searches body text

## Position Object (for inserts/moves)

Used with block insert/move operations:
- `{"position":"end", "pageId":"DOC_ID"}` - End of document
- `{"position":"start", "pageId":"DOC_ID"}` - Start of document
- `{"position":"end", "date":"today"}` - End of daily note
- `{"position":"before", "siblingId":"BLOCK_ID"}` - Before specific block
- `{"position":"after", "siblingId":"BLOCK_ID"}` - After specific block

## Block Types Quick Reference

**text** - markdown (required), textStyle (body|h1|h2|h3|h4|caption), listStyle (none|bullet|numbered|toggle|task), decorations ([callout]|[quote]), color (#RRGGBB), indentationLevel (0-5)

**page** - markdown (required), textStyle (page|card), content (child blocks array)

**code** - rawCode (required), language (javascript|python|bash|etc.)

**image** - url (required), altText, size (fit|fill), width (auto|fullWidth)

**table** - markdown with pipe table syntax

**line** - lineStyle (strong|regular|light|extraLight|pageBreak)

## Common Workflows

**Create document with content:**
```bash
DOC=$(./scripts/craft-api.sh create-doc "Project Plan" | jq -r '.items[0].id')
./scripts/craft-api.sh insert "$DOC" "## Overview

Project goals here."
```

**Add to today's daily note:**
```bash
./scripts/craft-api.sh insert-daily "## Meeting Notes

- Discussion points
- Action items"
```

**Task workflow:**
```bash
./scripts/craft-api.sh create-task "Review proposal" tomorrow
./scripts/craft-api.sh tasks active                    # See due tasks
./scripts/craft-api.sh complete-task TASK_ID
```

**Link doc in daily note:**
```bash
DOC=$(./scripts/craft-api.sh create-doc "Meeting: Kickoff" | jq -r '.items[0].id')
./scripts/craft-api.sh insert-daily "- [Meeting: Kickoff](block://$DOC)"
```

## Date Formats

Relative: today, tomorrow, yesterday
Absolute: YYYY-MM-DD (e.g., 2025-01-15)

## Important Notes

1. **Production data** - Only make reversible changes
2. **Document ID = Root Block ID** - Use doc IDs with block endpoints
3. **Verify responses** - Check JSON for errors
4. **Pipe to jq** - Readable output: `| jq` or `| jq -r '.items[0].id'`

## Reference Files

Load as needed for specific operations:

- **`reference/api.md`** - Full endpoint parameters, for operations script doesn't cover
- **`reference/markdown.md`** - Block types, formatting, Craft markdown extensions
- **`reference/search.md`** - Search strategies, regex patterns, date filters
- **`reference/tasks.md`** - Task workflows, repeating tasks, locations
- **`reference/collections.md`** - Collection schemas, property types, relations
