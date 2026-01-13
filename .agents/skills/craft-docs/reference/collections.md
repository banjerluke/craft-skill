# Collections (Databases)

Structured databases embedded in documents with custom schemas and multiple views.

## Property Types

text, number, date, url, email, phone, boolean, singleSelect (dropdown), multiSelect (tags), blockLink, relation

Select colors: gray, brown, orange, yellow, green, lime, blue, purple, pink, red

## Schema Structure

```json
{"key":"tasks","name":"Tasks","contentPropDetails":{"key":"title","name":"Title"},"properties":[{"key":"status","name":"Status","type":"singleSelect","options":[{"name":"Todo","color":"gray"},{"name":"Done","color":"green"}]}]}
```

## Item Structure

```json
{"id":"item-123","title":"Task Title","properties":{"status":"In Progress","priority":"High"},"content":[{"id":"block-1","type":"text","markdown":"Description"}]}
```

## Create Collection

```bash
curl -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/collections" \
  -d '{"position":{"position":"end","pageId":"DOC_ID"},"schema":{"name":"Project Tasks","contentPropDetails":{"name":"Task"},"properties":[{"name":"Status","type":"singleSelect","options":[{"name":"Todo","color":"gray"},{"name":"In Progress","color":"lime"},{"name":"Done","color":"green"}]},{"name":"Due Date","type":"date"}]}}'
```

## Update Schema

Preserve existing property `key` values to maintain data:

```bash
curl -X PUT -H "$AUTH" -H "Content-Type: application/json" "$BASE/collections/COL_ID/schema" \
  -d '{"schema":{"name":"Updated Name","properties":[{"key":"existing-key","name":"Renamed","type":"singleSelect","options":[...]}]}}'
```

## Allow New Select Options

```bash
curl -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/collections/COL_ID/items" \
  -d '{"items":[{"title":"Task","properties":{"status":"New Status"}}],"allowNewSelectOptions":true}'
```

## Relations

Link items between collections. Two-way relations sync automatically - only set one side.

```json
{"name":"Related Tasks","type":"relation","collectionId":"TASKS_COLLECTION_ID"}
```

## Example Schema (Task Tracker)

```json
{"properties":[{"name":"Status","type":"singleSelect","options":[{"name":"Backlog","color":"gray"},{"name":"Todo","color":"blue"},{"name":"In Progress","color":"lime"},{"name":"Done","color":"green"}]},{"name":"Priority","type":"singleSelect","options":[{"name":"P0","color":"red"},{"name":"P1","color":"orange"},{"name":"P2","color":"yellow"},{"name":"P3","color":"gray"}]},{"name":"Assignee","type":"text"},{"name":"Due Date","type":"date"}]}
```
