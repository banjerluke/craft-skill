# Craft API Reference

Base: `https://connect.craft.do/links/ECn7LIp9TGs/api/v1`
Auth: `-H "Authorization: Bearer $CRAFT_API_KEY"`

## Blocks

`GET /blocks` - Fetch content
- `id` (string, required*): block/document ID
- `date` (string, required*): daily note date (today/tomorrow/yesterday/YYYY-MM-DD)
- `maxDepth` (number): -1=all, 0=block only, 1=direct children
- `fetchMetadata` (boolean): include timestamps, createdBy, etc.
*Use id OR date, not both.
Headers: `Accept: application/json` (default) or `text/markdown`

`POST /blocks` - Insert content
Body: `{"blocks": [{...}], "position": {...}}` or `{"markdown": "...", "position": {...}}`
Block fields: type, markdown, textStyle(body|h1|h2|h3|h4|caption), listStyle(none|bullet|numbered|toggle|task), indentationLevel(0-5), decorations([callout,quote]), color(#RRGGBB)
Position: `{position:"start|end", pageId:"ID"}` or `{position:"start|end", date:"today"}` or `{position:"before|after", siblingId:"ID"}`

`PUT /blocks` - Update blocks
Body: `{"blocks": [{"id":"BLOCK_ID", "markdown":"new content", ...}]}`
Note: type is immutable, only include fields to update.

`DELETE /blocks` - Delete blocks
Body: `{"blockIds": ["ID1", "ID2"]}`

`PUT /blocks/move` - Move blocks
Body: `{"blockIds": ["ID"], "position": {...}}`

Block types:
- text: markdown (required), textStyle, listStyle, indentationLevel, decorations, color, font, textAlignment, taskInfo
- page: markdown (required), textStyle(page|card), cardLayout, content (child blocks)
- code: rawCode (required), language
- image: url (required), altText, size(fit|fill), width(auto|fullWidth)
- video: url (required), altText, size, width
- file: url (required), fileName, fileSize, mimeType, blockLayout
- richUrl: url (required), title, description, layout
- line: lineStyle(strong|regular|light|extraLight|pageBreak)
- table: markdown (required, table syntax)

## Documents

`GET /documents` - List documents
- `location` (string): unsorted|trash|templates|daily_notes
- `folderIds` (string[]): filter by folders (recursive)
- `createdDateGte/Lte`, `lastModifiedDateGte/Lte`, `dailyNoteDateGte/Lte` (string): date filters
- `fetchMetadata` (boolean): include timestamps
Warning: without location/folderIds returns ALL documents.

`POST /documents` - Create documents
Body: `{"documents": [{"title":"..."}], "destination": {"destination":"unsorted|templates"}}` or `{"destination": {"folderId":"ID"}}`

`DELETE /documents` - Soft delete (move to trash)
Body: `{"documentIds": ["ID1", "ID2"]}`

`PUT /documents/move` - Move documents
Body: `{"documentIds": ["ID"], "destination": {"destination":"unsorted|templates"}}` or `{"destination": {"folderId":"ID"}}`

`GET /documents/search` - Search all documents
- `include` (string|string[]): search terms (AND)
- `regexps` (string|string[]): RE2 patterns (AND)
- `location`, `folderIds`, `documentIds`: filters
- Date filters: createdDateGte/Lte, lastModifiedDateGte/Lte, dailyNoteDateGte/Lte
- `fetchMetadata` (boolean)

`GET /documents/{docId}/search` - Search within document
- `pattern` (string): RE2 regex
- `caseSensitive` (boolean, default false)
- `beforeBlockCount`, `afterBlockCount` (number, default 5): context

## Folders

`GET /folders` - List all folders with document counts
Response includes builtIn (unsorted, trash, templates) and folders array with id, name, documentCount, subfolders.

`POST /folders` - Create folders
Body: `{"folders": [{"name":"...", "parentFolderId":"..."}]}`
Omit parentFolderId for root level.

`DELETE /folders` - Delete folders
Body: `{"folderIds": ["ID"]}`
Contents move to parent or unsorted.

`PUT /folders/move` - Move folders
Body: `{"folderIds": ["ID"], "destination": {"destination":"root"}}` or `{"destination": {"parentFolderId":"ID"}}`

## Collections

`GET /collections` - List all collections
- `documentIds` (string[]): optional filter

`POST /collections` - Create collection
Body: `{"position": {...}, "schema": {"name":"...", "contentPropDetails":{"name":"Title"}, "properties":[...]}}`
Property types: text, number, date, url, email, phone, boolean, singleSelect, multiSelect, blockLink, relation
Select options: `{"name":"Option", "color":"gray|lime|yellow|..."}`

`GET /collections/{id}/schema` - Get schema
- `format`: schema (editable) or json-schema-items (validation)

`PUT /collections/{id}/schema` - Update schema
Body: `{"schema": {"name":"...", "properties":[{"key":"existing-key", ...}]}}`
Keep existing property keys to preserve data.

`GET /collections/{id}/items` - Get items
- `format`: json or markdown
- `maxDepth` (number): -1=all

`POST /collections/{id}/items` - Add items
Body: `{"items": [{"title":"...", "properties":{"key":"value"}}], "allowNewSelectOptions":false}`

`PUT /collections/{id}/items` - Update items
Body: `{"itemsToUpdate": [{"id":"ID", "title":"...", "properties":{...}}]}`

`DELETE /collections/{id}/items` - Delete items
Body: `{"idsToDelete": ["ID1", "ID2"]}`

## Tasks

`GET /tasks` - Get tasks by scope
- `scope` (required): active|upcoming|inbox|logbook|document
- `documentId` (required if scope=document)
Scopes: active=due now, upcoming=future, inbox=inbox, logbook=completed/cancelled, document=specific doc

`POST /tasks` - Create tasks
Body: `{"tasks": [{"markdown":"...", "taskInfo":{"state":"todo|done|canceled", "scheduleDate":"...", "deadlineDate":"..."}, "location":{"type":"inbox|dailyNote|document", "date":"...", "documentId":"..."}, "repeat":{"type":"flexible|fixed", "frequency":"daily|weekly|monthly|yearly", "interval":1}}]}`

`PUT /tasks` - Update tasks
Body: `{"tasksToUpdate": [{"id":"ID", "markdown":"...", "taskInfo":{...}, "location":{...}}]}`
Note: inbox tasks marked done/canceled auto-move to logbook.

`DELETE /tasks` - Delete tasks
Body: `{"idsToDelete": ["ID1", "ID2"]}`

## Time

`GET /time` - Get space timezone info
Returns: spaceTimezone, spaceTime, utcTime

## Markdown Extensions

Standard markdown plus:
- Block links: `[text](block://blockId)`
- Date links: `[text](date://YYYY-MM-DD)`
- Callouts: `<callout>content</callout>`
- Captions: `<caption>text</caption>`
- Highlights: `<highlight color="#FF0000">text</highlight>`
- Nested pages: `<page textStyle="card"><pageTitle>Title</pageTitle><content>...</content></page>`

## Errors

Format: `{"error": {"code":"ERROR_CODE", "message":"..."}}`
Status codes: 200=success, 400=bad request, 404=not found, 500=server error
