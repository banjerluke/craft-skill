# Collections (Databases)

Collections are structured databases embedded in documents with custom schemas, multiple views, and relations.

## Script Commands

```bash
./scripts/craft-api.sh collections                    # List all collections
./scripts/craft-api.sh collection-schema COL_ID       # Get schema
./scripts/craft-api.sh collection-items COL_ID        # Get all items
./scripts/craft-api.sh add-item COL_ID '{"title":"X", "properties":{"status":"Todo"}}'
./scripts/craft-api.sh update-item COL_ID '{"id":"ITEM_ID", "properties":{"status":"Done"}}'
./scripts/craft-api.sh delete-items COL_ID "id1,id2"  # Comma-separated IDs
```

## Property Types

| Type | Description | Options |
|------|-------------|---------|
| `text` | Plain text | - |
| `number` | Numeric | - |
| `date` | Date picker | - |
| `url` | Web link | - |
| `email` | Email address | - |
| `phone` | Phone number | - |
| `boolean` | Checkbox | - |
| `singleSelect` | Dropdown (one) | `options` array |
| `multiSelect` | Tags (multiple) | `options` array |
| `blockLink` | Link to block | - |
| `relation` | Link to collection item | `collectionId` |

## Select Option Colors

`gray`, `brown`, `orange`, `yellow`, `green`, `lime`, `blue`, `purple`, `pink`, `red`

## Schema Structure

```json
{
  "key": "tasks",
  "name": "Tasks",
  "contentPropDetails": {"key": "title", "name": "Title"},
  "properties": [
    {"key": "status", "name": "Status", "type": "singleSelect",
     "options": [{"name": "Todo", "color": "gray"}, {"name": "Done", "color": "green"}]}
  ]
}
```

## Item Structure

```json
{
  "id": "item-123",
  "title": "Task Title",
  "properties": {"status": "In Progress", "priority": "High"},
  "content": [{"id": "block-1", "type": "text", "markdown": "Description"}]
}
```

## Advanced: Create Collection

```bash
curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/collections" \
  -d '{
    "position": {"position": "end", "pageId": "DOC_ID"},
    "schema": {
      "name": "Project Tasks",
      "contentPropDetails": {"name": "Task"},
      "properties": [
        {"name": "Status", "type": "singleSelect", "options": [
          {"name": "Todo", "color": "gray"},
          {"name": "In Progress", "color": "lime"},
          {"name": "Done", "color": "green"}
        ]},
        {"name": "Due Date", "type": "date"}
      ]
    }
  }'
```

## Advanced: Update Schema

Preserve existing property `key` values to maintain data:

```bash
curl -s -X PUT -H "$AUTH" -H "Content-Type: application/json" "$BASE/collections/COL_ID/schema" \
  -d '{"schema": {"name": "Updated Name", "properties": [{"key": "existing-key", "name": "Renamed", "type": "singleSelect", "options": [...]}]}}'
```

## Advanced: Allow New Select Options

```bash
curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/collections/COL_ID/items" \
  -d '{"items": [{"title": "Task", "properties": {"status": "New Status"}}], "allowNewSelectOptions": true}'
```

## Advanced: Relations

Link items between collections:

```json
{"name": "Related Tasks", "type": "relation", "collectionId": "TASKS_COLLECTION_ID"}
```

Two-way relations sync automatically - only set one side.

## Common Schema Patterns

### Task Tracker
```json
{"properties": [
  {"name": "Status", "type": "singleSelect", "options": [
    {"name": "Backlog", "color": "gray"}, {"name": "Todo", "color": "blue"},
    {"name": "In Progress", "color": "lime"}, {"name": "Done", "color": "green"}]},
  {"name": "Priority", "type": "singleSelect", "options": [
    {"name": "P0", "color": "red"}, {"name": "P1", "color": "orange"},
    {"name": "P2", "color": "yellow"}, {"name": "P3", "color": "gray"}]},
  {"name": "Assignee", "type": "text"},
  {"name": "Due Date", "type": "date"}
]}
```

### Contact List
```json
{"properties": [
  {"name": "Company", "type": "text"},
  {"name": "Email", "type": "email"},
  {"name": "Phone", "type": "phone"},
  {"name": "Category", "type": "singleSelect", "options": [
    {"name": "Client", "color": "green"}, {"name": "Vendor", "color": "blue"}]},
  {"name": "Last Contact", "type": "date"}
]}
```

### Reading List
```json
{"properties": [
  {"name": "Author", "type": "text"},
  {"name": "Status", "type": "singleSelect", "options": [
    {"name": "To Read", "color": "gray"}, {"name": "Reading", "color": "lime"},
    {"name": "Finished", "color": "green"}]},
  {"name": "Rating", "type": "singleSelect", "options": [
    {"name": "5 Stars", "color": "green"}, {"name": "4 Stars", "color": "lime"},
    {"name": "3 Stars", "color": "yellow"}]},
  {"name": "URL", "type": "url"}
]}
```
