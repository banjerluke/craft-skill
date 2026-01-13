# Craft API Endpoints

For operations not covered by `scripts/craft-api.sh`. Use script when possible.

Base: `$BASE` = `https://connect.craft.do/links/ECn7LIp9TGs/api/v1`
Auth: `-H "Authorization: Bearer $CRAFT_API_KEY"`

## Blocks

**GET /blocks** - Fetch content
- `id` (required*) - Block or document ID
- `date` (required*) - Daily note: today, tomorrow, yesterday, YYYY-MM-DD
- `maxDepth` - Depth: -1 (all), 0 (block only), 1 (direct children)
- `fetchMetadata` - Include timestamps, createdBy, etc.
- *Use `id` OR `date`, not both
- Header `Accept: text/markdown` for markdown output (default: JSON)

**POST /blocks** - Insert content
```json
{"markdown":"## Content", "position":{"position":"end","pageId":"DOC_ID"}}
{"blocks":[{"type":"text","markdown":"Content"}], "position":{...}}
```

**PUT /blocks** - Update blocks
```json
{"blocks":[{"id":"BLOCK_ID","markdown":"New content"}]}
```

**DELETE /blocks** - Delete blocks
```json
{"blockIds":["ID1","ID2"]}
```

**PUT /blocks/move** - Move blocks
```json
{"blockIds":["ID"], "position":{"position":"end","pageId":"TARGET_DOC"}}
```

**GET /blocks/search** - Search within document
- `blockId` (required) - Document to search
- `pattern` (required) - RE2 regex
- `caseSensitive` - Default false
- `beforeBlockCount`, `afterBlockCount` - Context blocks

## Documents

**GET /documents** - List documents
- `location` - unsorted, trash, templates, daily_notes
- `folderId` - Filter by folder (recursive)
- `fetchMetadata` - Include timestamps
- Date filters: `createdDateGte`, `createdDateLte`, `lastModifiedDateGte`, `lastModifiedDateLte`, `dailyNoteDateGte`, `dailyNoteDateLte`
- Without filters returns ALL documents (potentially large)

**POST /documents** - Create documents
```json
{"documents":[{"title":"Doc Title"}], "destination":{"destination":"unsorted"}}
{"documents":[{"title":"Doc Title"}], "destination":{"folderId":"FOLDER_ID"}}
```

**DELETE /documents** - Soft delete (to trash)
```json
{"documentIds":["ID1","ID2"]}
```

**PUT /documents/move** - Move documents
```json
{"documentIds":["ID"], "destination":{"destination":"unsorted"}}
{"documentIds":["ID"], "destination":{"folderId":"FOLDER_ID"}}
```

**GET /documents/search** - Search all documents
- `include` - Search terms (string or array, AND logic)
- `regexps` - RE2 patterns (string or array)
- `location`, `folderIds`, `documentIds` - Filters (mutually exclusive)
- Date filters same as GET /documents
- `fetchMetadata` - Include timestamps

## Folders

**GET /folders** - List all folders with document counts
Returns: unsorted, trash, templates (built-in) + user folders with nested structure

**POST /folders** - Create folders
```json
{"folders":[{"name":"Folder Name"}]}
{"folders":[{"name":"Subfolder","parentFolderId":"PARENT_ID"}]}
```

**DELETE /folders** - Delete folders (contents move to parent or unsorted)
```json
{"folderIds":["ID"]}
```

**PUT /folders/move** - Move folders
```json
{"folderIds":["ID"], "destination":"root"}
{"folderIds":["ID"], "destination":{"parentFolderId":"PARENT_ID"}}
```

## Tasks

**GET /tasks** - Get tasks
- `scope` (required) - active (due now), upcoming (future), inbox, logbook (completed), document
- `documentId` - Required when scope=document

**POST /tasks** - Create tasks
```json
{"tasks":[{"markdown":"Task text","location":{"type":"inbox"}}]}
{"tasks":[{"markdown":"Task","taskInfo":{"scheduleDate":"tomorrow"},"location":{"type":"inbox"}}]}
{"tasks":[{"markdown":"Task","location":{"type":"dailyNote","date":"today"}}]}
{"tasks":[{"markdown":"Task","location":{"type":"document","documentId":"DOC_ID"}}]}
```

**PUT /tasks** - Update tasks
```json
{"tasksToUpdate":[{"id":"ID","taskInfo":{"state":"done"}}]}
{"tasksToUpdate":[{"id":"ID","taskInfo":{"scheduleDate":"tomorrow"}}]}
{"tasksToUpdate":[{"id":"ID","location":{"type":"inbox"}}]}
```
Note: Inbox tasks marked done/canceled auto-move to logbook

**DELETE /tasks** - Delete tasks
```json
{"idsToDelete":["ID1","ID2"]}
```

## Collections

**GET /collections** - List all collections
- `documentIds` - Optional filter

**GET /collections/{id}/schema** - Get schema
- `format` - schema (editable) or json-schema-items (validation)

**PUT /collections/{id}/schema** - Update schema (preserve property keys)

**GET /collections/{id}/items** - Get items
- `maxDepth` - Nested content depth (-1 for all)

**POST /collections/{id}/items** - Add items
```json
{"items":[{"title":"Item","properties":{"status":"Todo"}}]}
```

**PUT /collections/{id}/items** - Update items
```json
{"itemsToUpdate":[{"id":"ID","properties":{"status":"Done"}}]}
```

**DELETE /collections/{id}/items** - Delete items
```json
{"idsToDelete":["ID1","ID2"]}
```

## Time

**GET /time** - Space timezone
Returns: spaceTimezone, spaceTime, utcTime

## Errors

Format: `{"error":{"code":"ERROR_CODE","message":"..."}}`
Status: 200 (success), 400 (bad request), 404 (not found), 500 (server error)
