# Craft Markdown & Block Types

## Craft Link Extensions

```markdown
[Link to block](block://BLOCK_ID)
[January 15, 2025](date://2025-01-15)
[Today](date://today)
```

## Craft Block Extensions

**Callouts:** `<callout>Important note</callout>` or `"decorations":["callout"]`

**Quotes:** `<quote>Quoted text</quote>` or `"decorations":["quote"]`

**Captions:** `<caption>Small text</caption>` or `"textStyle":"caption"`

**Highlights:** `<highlight color="#FF0000">Red</highlight>`, `<highlight color="#FFD93D">Yellow</highlight>`, `<highlight color="#6BCB77">Green</highlight>`

**Nested pages:**
```markdown
<page textStyle="card"><pageTitle>Title</pageTitle><content>Content</content></page>
```

## Block Types

### text
Required: `markdown`
Optional:
- `textStyle`: body|h1|h2|h3|h4|caption (default: body)
- `listStyle`: none|bullet|numbered|toggle|task
- `decorations`: [callout]|[quote]|[callout,quote]
- `indentationLevel`: 0-5
- `color`: background #RRGGBB
- `font`: system|serif|mono (default: system)
- `textAlignment`: left|center|right (default: left)
- `taskInfo`: `{"state":"todo|done|canceled"}`

```json
{"type":"text","markdown":"Content","textStyle":"h2","listStyle":"bullet","decorations":["callout"]}
```

### page
Creates nested page or card. Required: `markdown` (title)
Optional:
- `textStyle`: page|card
- `content`: array of child blocks

```json
{"type":"page","markdown":"Card Title","textStyle":"card","content":[{"type":"text","markdown":"Nested content"}]}
```

### code
Required: `rawCode`
Optional: `language` (javascript, typescript, python, ruby, go, rust, java, swift, bash, sql, json, yaml, html, css, etc.)

```json
{"type":"code","rawCode":"console.log('hi')","language":"javascript"}
```

### image
Required: `url`
Optional:
- `altText`: description
- `size`: fit|fill
- `width`: auto|fullWidth

```json
{"type":"image","url":"https://...","altText":"Description","size":"fit"}
```

### video
Required: `url`
Optional: `altText`, `size`, `width`

### file
Required: `url`
Optional: `fileName`, `fileSize`, `mimeType`, `blockLayout`

### richUrl
URL preview card. Required: `url`
Optional: `title`, `description`, `layout`

### table
Required: `markdown` (pipe table syntax)

```json
{"type":"table","markdown":"| H1 | H2 |\n|---|---|\n| A | B |"}
```

### line
Horizontal divider. Optional: `lineStyle` (strong|regular|light|extraLight|pageBreak)

```json
{"type":"line","lineStyle":"regular"}
```

## Insert Examples

**Callout block:**
```bash
curl -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/blocks" \
  -d '{"blocks":[{"type":"text","markdown":"Important","decorations":["callout"]}],"position":{"position":"end","pageId":"DOC_ID"}}'
```

**Code block:**
```bash
curl -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/blocks" \
  -d '{"blocks":[{"type":"code","rawCode":"def hello():\n  print(\"hi\")","language":"python"}],"position":{"position":"end","pageId":"DOC_ID"}}'
```

**Card with content:**
```bash
curl -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/blocks" \
  -d '{"blocks":[{"type":"page","markdown":"Section","textStyle":"card","content":[{"type":"text","markdown":"Details"}]}],"position":{"position":"end","pageId":"DOC_ID"}}'
```

**Heading with color:**
```bash
curl -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/blocks" \
  -d '{"blocks":[{"type":"text","markdown":"## Warning","color":"#FFE4E1"}],"position":{"position":"end","pageId":"DOC_ID"}}'
```
