# Markdown Extensions

Standard markdown plus Craft-specific extensions.

## Craft Link Extensions

```markdown
[Link to block](block://BLOCK_ID)
[January 15, 2025](date://2025-01-15)
[Today's note](date://today)
```

## Craft Block Extensions

### Callouts

```markdown
<callout>Important note here</callout>
```

Or via block properties: `"decorations": ["callout"]`

### Quotes

```markdown
<quote>Quoted text</quote>
```

Or via block properties: `"decorations": ["quote"]`

### Captions

```markdown
<caption>Small caption text</caption>
```

Or via block properties: `"textStyle": "caption"`

### Highlights

```markdown
<highlight color="#FF0000">Red text</highlight>
<highlight color="#FFD93D">Yellow text</highlight>
<highlight color="#6BCB77">Green text</highlight>
```

### Nested Pages

```markdown
<page textStyle="card">
  <pageTitle>Card Title</pageTitle>
  <content>Content inside</content>
</page>
```

## Text Styles

| Style | Markdown | API textStyle |
|-------|----------|---------------|
| Body | (default) | `body` |
| Heading 1 | `# H1` | `h1` |
| Heading 2 | `## H2` | `h2` |
| Heading 3 | `### H3` | `h3` |
| Heading 4 | `#### H4` | `h4` |
| Caption | `<caption>` | `caption` |
| Page title | - | `page` |
| Card title | - | `card` |

## List Styles

| Style | Description |
|-------|-------------|
| `none` | No marker |
| `bullet` | Bullet points |
| `numbered` | Numbered list |
| `toggle` | Collapsible |
| `task` | Checkbox |

## Block Types

### Text Block

```json
{"type": "text", "markdown": "Content", "textStyle": "body", "listStyle": "bullet",
 "indentationLevel": 0, "decorations": ["callout"], "color": "#FFE4E1", "font": "serif"}
```

### Page/Card Block

```json
{"type": "page", "markdown": "Title", "textStyle": "card",
 "content": [{"type": "text", "markdown": "Nested content"}]}
```

### Code Block

```json
{"type": "code", "rawCode": "function hello() {}", "language": "javascript"}
```

Languages: `javascript`, `typescript`, `python`, `ruby`, `go`, `rust`, `java`, `swift`, `bash`, `sql`, `json`, `yaml`, `html`, `css`, etc.

### Image Block

```json
{"type": "image", "url": "https://...", "altText": "Description", "size": "fit", "width": "auto"}
```

Size: `fit`, `fill` | Width: `auto`, `fullWidth`

### Horizontal Line

```json
{"type": "line", "lineStyle": "regular"}
```

Styles: `strong`, `regular`, `light`, `extraLight`, `pageBreak`

### Table Block

```json
{"type": "table", "markdown": "| H1 | H2 |\n|---|---|\n| A | B |"}
```

### Rich URL Preview

```json
{"type": "richUrl", "url": "https://...", "title": "Title", "description": "Desc"}
```

### Video/File Blocks

```json
{"type": "video", "url": "https://...", "altText": "Video"}
{"type": "file", "url": "https://...", "fileName": "doc.pdf", "mimeType": "application/pdf"}
```

## Fonts

| Font | Description |
|------|-------------|
| `system` | San Francisco (default) |
| `serif` | Serif font |
| `mono` | Monospace |

## Text Alignment

`left` (default), `center`, `right`

## Indentation

`indentationLevel`: 0-5

## Block Colors

Apply background color: `"color": "#FFE4E1"`

## Insert Block Examples

Insert callout:
```bash
curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/blocks" \
  -d '{"blocks": [{"type": "text", "markdown": "Note", "decorations": ["callout"]}], "position": {"position": "end", "pageId": "DOC_ID"}}'
```

Insert code:
```bash
curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/blocks" \
  -d '{"blocks": [{"type": "code", "rawCode": "console.log(\"hi\")", "language": "javascript"}], "position": {"position": "end", "pageId": "DOC_ID"}}'
```

Insert card with content:
```bash
curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" "$BASE/blocks" \
  -d '{"blocks": [{"type": "page", "markdown": "Card Title", "textStyle": "card", "content": [{"type": "text", "markdown": "Content"}]}], "position": {"position": "end", "pageId": "DOC_ID"}}'
```
