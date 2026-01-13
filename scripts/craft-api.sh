#!/bin/bash
# Craft API Helper Script
# Usage: ./craft-api.sh <command> [options]

BASE_URL="https://connect.craft.do/links/ECn7LIp9TGs/api/v1"
CONFIG_FILE="$HOME/.config/craft/api-key"

# Get API key from env var or config file
get_api_key() {
    if [ -n "$CRAFT_API_KEY" ]; then
        echo "$CRAFT_API_KEY"
    elif [ -f "$CONFIG_FILE" ]; then
        cat "$CONFIG_FILE"
    else
        echo "Error: CRAFT_API_KEY not set and $CONFIG_FILE not found" >&2
        echo "Set via: export CRAFT_API_KEY='your-key'" >&2
        echo "Or: mkdir -p ~/.config/craft && echo 'your-key' > ~/.config/craft/api-key" >&2
        exit 1
    fi
}

API_KEY=$(get_api_key) || exit 1
AUTH_HEADER="Authorization: Bearer $API_KEY"

show_help() {
    cat << EOF
Craft API Helper

Usage: ./craft-api.sh <command> [options]

READ COMMANDS:
  folders                    List all folders with document counts
  documents [location]       List documents (location: unsorted|trash|templates|daily_notes)
  docs-in <folder_id>        List documents in a specific folder
  titles                     List all document titles (quick scan)
  find-title <term>          Search document titles only
  get <id>                   Get block/document content (JSON)
  get-md <id>                Get block/document as markdown
  daily [date]               Get daily note (default: today)
  search <term>              Search content across all documents
  search-regex <pattern>     Search with RE2 regex pattern
  search-in <doc_id> <pattern>  Search within a document
  fetch <url>                Fetch content from Craft URL (https://s.craft.me/...)
  tasks <scope>              Get tasks (scope: active|upcoming|inbox|logbook)
  collections                List all collections
  collection-schema <id>     Get collection schema
  collection-items <id>      Get all items from a collection
  time                       Get space timezone info

WRITE COMMANDS:
  create-doc <title> [folder_id]     Create document (optionally in folder)
  delete-doc <doc_id>                Delete document (move to trash)
  insert <doc_id> <markdown>         Insert content at end of document
  insert-daily <markdown> [date]     Insert content into daily note (default: today)
  update <block_id> <markdown>       Update block content
  delete-block <block_id>            Delete a block
  move-doc <doc_id> <folder_id>      Move document to folder
  move-doc-unsorted <doc_id>         Move document to unsorted
  create-task <text> [schedule_date] Create task in inbox
  complete-task <task_id>            Mark task as done
  cancel-task <task_id>              Mark task as cancelled
  delete-task <task_id>              Delete a task
  add-item <collection_id> <json>    Add item to collection
  update-item <collection_id> <json> Update collection item
  delete-items <collection_id> <ids> Delete collection items (comma-separated)
  create-folder <name> [parent_id]   Create folder (optionally nested)

Examples:
  ./craft-api.sh folders
  ./craft-api.sh find-title "Q1 2025"
  ./craft-api.sh fetch https://s.craft.me/IJV86cWu7AodJD
  ./craft-api.sh create-doc "Meeting Notes"
  ./craft-api.sh insert DOC_ID "## Section\\n\\nContent here"
  ./craft-api.sh create-task "Review proposal" tomorrow
  ./craft-api.sh collection-items COL_ID
  ./craft-api.sh search-in DOC_ID "TODO"
EOF
}

case "$1" in
    # ============ READ COMMANDS ============

    fetch)
        if [ -z "$2" ]; then
            echo "Error: Craft URL required"
            echo "Usage: ./craft-api.sh fetch https://s.craft.me/BLOCK_ID"
            exit 1
        fi

        # Check if this is a short URL or full docs.craft.do URL that needs resolution
        if echo "$2" | grep -q "s\.craft\.me"; then
            # Follow redirect to get the web document ID
            REDIRECT_URL=$(curl -s -I -o /dev/null -w '%{redirect_url}' "$2")
            if [ -z "$REDIRECT_URL" ]; then
                echo "Error: Could not resolve short URL: $2" >&2
                exit 1
            fi

            # Extract web document ID from redirect URL (format: /d/SPACE_ID/DOC_ID)
            WEB_DOC_ID=$(echo "$REDIRECT_URL" | sed -E 's|.*/d/[^/]+/([^/?]+).*|\1|')
            if [ -z "$WEB_DOC_ID" ]; then
                echo "Error: Could not extract document ID from redirect URL" >&2
                exit 1
            fi

            # Search all documents to find the one with matching clickableLink
            API_DOC_ID=$(curl -s -H "$AUTH_HEADER" "$BASE_URL/documents?fetchMetadata=true" | \
                jq -r ".items[] | select(.clickableLink | test(\"$WEB_DOC_ID\"; \"i\")) | .id" | head -1)

            if [ -z "$API_DOC_ID" ] || [ "$API_DOC_ID" = "null" ]; then
                echo "Error: Document not found in connected space. The short URL may be from a different space." >&2
                exit 1
            fi
            BLOCK_ID="$API_DOC_ID"
        elif echo "$2" | grep -q "docs\.craft\.do"; then
            # Extract web document ID directly from URL (format: /d/SPACE_ID/DOC_ID)
            WEB_DOC_ID=$(echo "$2" | sed -E 's|.*/d/[^/]+/([^/?]+).*|\1|')
            if [ -z "$WEB_DOC_ID" ]; then
                echo "Error: Could not extract document ID from URL: $2" >&2
                exit 1
            fi

            # Search all documents to find the one with matching clickableLink
            API_DOC_ID=$(curl -s -H "$AUTH_HEADER" "$BASE_URL/documents?fetchMetadata=true" | \
                jq -r ".items[] | select(.clickableLink | test(\"$WEB_DOC_ID\"; \"i\")) | .id" | head -1)

            if [ -z "$API_DOC_ID" ] || [ "$API_DOC_ID" = "null" ]; then
                echo "Error: Document not found in connected space. The URL may be from a different space." >&2
                exit 1
            fi
            BLOCK_ID="$API_DOC_ID"
        else
            # Direct block ID provided
            BLOCK_ID="${2##*/}"
            BLOCK_ID="${BLOCK_ID%%\?*}"
        fi

        if [ -z "$BLOCK_ID" ]; then
            echo "Error: Could not extract block ID from URL: $2" >&2
            exit 1
        fi
        curl -s -H "$AUTH_HEADER" -H "Accept: text/markdown" "$BASE_URL/blocks?id=$BLOCK_ID"
        ;;

    folders)
        curl -s -H "$AUTH_HEADER" "$BASE_URL/folders" | jq
        ;;

    documents)
        if [ -n "$2" ]; then
            curl -s -H "$AUTH_HEADER" "$BASE_URL/documents?location=$2" | jq
        else
            curl -s -H "$AUTH_HEADER" "$BASE_URL/documents" | jq
        fi
        ;;

    docs-in)
        if [ -z "$2" ]; then
            echo "Error: Folder ID required"
            echo "Usage: ./craft-api.sh docs-in FOLDER_ID"
            echo "Tip: Run './craft-api.sh folders' to see available folder IDs"
            exit 1
        fi
        curl -s -H "$AUTH_HEADER" "$BASE_URL/documents?folderIds=$2" | jq
        ;;

    titles)
        # List all document titles for quick scanning
        curl -s -H "$AUTH_HEADER" "$BASE_URL/documents" | jq -r '.items[] | "\(.id)\t\(.title)"'
        ;;

    find-title)
        if [ -z "$2" ]; then
            echo "Error: Search term required"
            echo "Usage: ./craft-api.sh find-title \"keyword\""
            exit 1
        fi
        # Search titles case-insensitively
        curl -s -H "$AUTH_HEADER" "$BASE_URL/documents" | jq -r --arg term "$2" '.items[] | select(.title | test($term; "i")) | "\(.id)\t\(.title)"'
        ;;

    get)
        if [ -z "$2" ]; then
            echo "Error: Block ID required"
            exit 1
        fi
        curl -s -H "$AUTH_HEADER" "$BASE_URL/blocks?id=$2" | jq
        ;;

    get-md)
        if [ -z "$2" ]; then
            echo "Error: Block ID required"
            exit 1
        fi
        curl -s -H "$AUTH_HEADER" -H "Accept: text/markdown" "$BASE_URL/blocks?id=$2"
        ;;

    daily)
        DATE="${2:-today}"
        curl -s -H "$AUTH_HEADER" "$BASE_URL/blocks?date=$DATE" | jq
        ;;

    search)
        if [ -z "$2" ]; then
            echo "Error: Search term required"
            exit 1
        fi
        # URL encode the search term
        TERM=$(echo "$2" | jq -sRr @uri)
        RESULT=$(curl -s -H "$AUTH_HEADER" "$BASE_URL/documents/search?include=$TERM")

        # Check if results are empty and provide suggestions
        ITEM_COUNT=$(echo "$RESULT" | jq '.items | length')
        if [ "$ITEM_COUNT" -eq 0 ]; then
            echo "$RESULT" | jq
            echo ""
            echo "No results found. Try:"
            echo "  ./craft-api.sh find-title \"$2\"    # Search titles only"
            echo "  ./craft-api.sh titles | grep -i \"$2\"  # Scan all titles"
            echo "  ./craft-api.sh folders               # Browse by folder"
        else
            echo "$RESULT" | jq
        fi
        ;;

    tasks)
        SCOPE="${2:-active}"
        curl -s -H "$AUTH_HEADER" "$BASE_URL/tasks?scope=$SCOPE" | jq
        ;;

    collections)
        curl -s -H "$AUTH_HEADER" "$BASE_URL/collections" | jq
        ;;

    collection-schema)
        if [ -z "$2" ]; then
            echo "Error: Collection ID required"
            echo "Usage: ./craft-api.sh collection-schema COLLECTION_ID"
            exit 1
        fi
        curl -s -H "$AUTH_HEADER" "$BASE_URL/collections/$2/schema" | jq
        ;;

    collection-items)
        if [ -z "$2" ]; then
            echo "Error: Collection ID required"
            echo "Usage: ./craft-api.sh collection-items COLLECTION_ID"
            exit 1
        fi
        curl -s -H "$AUTH_HEADER" "$BASE_URL/collections/$2/items" | jq
        ;;

    search-regex)
        if [ -z "$2" ]; then
            echo "Error: Regex pattern required"
            echo "Usage: ./craft-api.sh search-regex \"pattern\""
            exit 1
        fi
        PATTERN=$(echo "$2" | jq -sRr @uri)
        curl -s -H "$AUTH_HEADER" "$BASE_URL/documents/search?regexps=$PATTERN" | jq
        ;;

    search-in)
        if [ -z "$2" ] || [ -z "$3" ]; then
            echo "Error: Document ID and pattern required"
            echo "Usage: ./craft-api.sh search-in DOC_ID \"pattern\""
            exit 1
        fi
        PATTERN=$(echo "$3" | jq -sRr @uri)
        curl -s -H "$AUTH_HEADER" "$BASE_URL/blocks/search?blockId=$2&pattern=$PATTERN&beforeBlockCount=2&afterBlockCount=2" | jq
        ;;

    time)
        curl -s -H "$AUTH_HEADER" "$BASE_URL/time" | jq
        ;;

    # ============ WRITE COMMANDS ============

    create-doc)
        if [ -z "$2" ]; then
            echo "Error: Document title required"
            echo "Usage: ./craft-api.sh create-doc \"Title\" [folder_id]"
            exit 1
        fi
        TITLE="$2"
        if [ -n "$3" ]; then
            # Create in specific folder
            curl -s -X POST -H "$AUTH_HEADER" -H "Content-Type: application/json" \
                "$BASE_URL/documents" \
                -d "{\"documents\": [{\"title\": \"$TITLE\"}], \"destination\": {\"folderId\": \"$3\"}}" | jq
        else
            # Create in unsorted
            curl -s -X POST -H "$AUTH_HEADER" -H "Content-Type: application/json" \
                "$BASE_URL/documents" \
                -d "{\"documents\": [{\"title\": \"$TITLE\"}], \"destination\": {\"destination\": \"unsorted\"}}" | jq
        fi
        ;;

    delete-doc)
        if [ -z "$2" ]; then
            echo "Error: Document ID required"
            echo "Usage: ./craft-api.sh delete-doc DOC_ID"
            exit 1
        fi
        curl -s -X DELETE -H "$AUTH_HEADER" -H "Content-Type: application/json" \
            "$BASE_URL/documents" \
            -d "{\"documentIds\": [\"$2\"]}" | jq
        ;;

    insert)
        if [ -z "$2" ] || [ -z "$3" ]; then
            echo "Error: Document ID and markdown required"
            echo "Usage: ./craft-api.sh insert DOC_ID \"## Markdown content\""
            exit 1
        fi
        DOC_ID="$2"
        MARKDOWN="$3"
        curl -s -X POST -H "$AUTH_HEADER" -H "Content-Type: application/json" \
            "$BASE_URL/blocks" \
            -d "{\"markdown\": $(echo "$MARKDOWN" | jq -Rs .), \"position\": {\"position\": \"end\", \"pageId\": \"$DOC_ID\"}}" | jq
        ;;

    insert-daily)
        if [ -z "$2" ]; then
            echo "Error: Markdown content required"
            echo "Usage: ./craft-api.sh insert-daily \"## Content\" [date]"
            exit 1
        fi
        MARKDOWN="$2"
        DATE="${3:-today}"
        curl -s -X POST -H "$AUTH_HEADER" -H "Content-Type: application/json" \
            "$BASE_URL/blocks" \
            -d "{\"markdown\": $(echo "$MARKDOWN" | jq -Rs .), \"position\": {\"position\": \"end\", \"date\": \"$DATE\"}}" | jq
        ;;

    update)
        if [ -z "$2" ] || [ -z "$3" ]; then
            echo "Error: Block ID and markdown required"
            echo "Usage: ./craft-api.sh update BLOCK_ID \"New content\""
            exit 1
        fi
        BLOCK_ID="$2"
        MARKDOWN="$3"
        curl -s -X PUT -H "$AUTH_HEADER" -H "Content-Type: application/json" \
            "$BASE_URL/blocks" \
            -d "{\"blocks\": [{\"id\": \"$BLOCK_ID\", \"markdown\": $(echo "$MARKDOWN" | jq -Rs .)}]}" | jq
        ;;

    delete-block)
        if [ -z "$2" ]; then
            echo "Error: Block ID required"
            echo "Usage: ./craft-api.sh delete-block BLOCK_ID"
            exit 1
        fi
        curl -s -X DELETE -H "$AUTH_HEADER" -H "Content-Type: application/json" \
            "$BASE_URL/blocks" \
            -d "{\"blockIds\": [\"$2\"]}" | jq
        ;;

    move-doc)
        if [ -z "$2" ] || [ -z "$3" ]; then
            echo "Error: Document ID and folder ID required"
            echo "Usage: ./craft-api.sh move-doc DOC_ID FOLDER_ID"
            exit 1
        fi
        curl -s -X PUT -H "$AUTH_HEADER" -H "Content-Type: application/json" \
            "$BASE_URL/documents/move" \
            -d "{\"documentIds\": [\"$2\"], \"destination\": {\"folderId\": \"$3\"}}" | jq
        ;;

    move-doc-unsorted)
        if [ -z "$2" ]; then
            echo "Error: Document ID required"
            echo "Usage: ./craft-api.sh move-doc-unsorted DOC_ID"
            exit 1
        fi
        curl -s -X PUT -H "$AUTH_HEADER" -H "Content-Type: application/json" \
            "$BASE_URL/documents/move" \
            -d "{\"documentIds\": [\"$2\"], \"destination\": {\"destination\": \"unsorted\"}}" | jq
        ;;

    create-task)
        if [ -z "$2" ]; then
            echo "Error: Task text required"
            echo "Usage: ./craft-api.sh create-task \"Task description\" [schedule_date]"
            exit 1
        fi
        TASK_TEXT="$2"
        if [ -n "$3" ]; then
            # With schedule date
            curl -s -X POST -H "$AUTH_HEADER" -H "Content-Type: application/json" \
                "$BASE_URL/tasks" \
                -d "{\"tasks\": [{\"markdown\": $(echo "$TASK_TEXT" | jq -Rs .), \"taskInfo\": {\"scheduleDate\": \"$3\"}, \"location\": {\"type\": \"inbox\"}}]}" | jq
        else
            # Without schedule date
            curl -s -X POST -H "$AUTH_HEADER" -H "Content-Type: application/json" \
                "$BASE_URL/tasks" \
                -d "{\"tasks\": [{\"markdown\": $(echo "$TASK_TEXT" | jq -Rs .), \"location\": {\"type\": \"inbox\"}}]}" | jq
        fi
        ;;

    complete-task)
        if [ -z "$2" ]; then
            echo "Error: Task ID required"
            echo "Usage: ./craft-api.sh complete-task TASK_ID"
            exit 1
        fi
        curl -s -X PUT -H "$AUTH_HEADER" -H "Content-Type: application/json" \
            "$BASE_URL/tasks" \
            -d "{\"tasksToUpdate\": [{\"id\": \"$2\", \"taskInfo\": {\"state\": \"done\"}}]}" | jq
        ;;

    cancel-task)
        if [ -z "$2" ]; then
            echo "Error: Task ID required"
            echo "Usage: ./craft-api.sh cancel-task TASK_ID"
            exit 1
        fi
        curl -s -X PUT -H "$AUTH_HEADER" -H "Content-Type: application/json" \
            "$BASE_URL/tasks" \
            -d "{\"tasksToUpdate\": [{\"id\": \"$2\", \"taskInfo\": {\"state\": \"canceled\"}}]}" | jq
        ;;

    delete-task)
        if [ -z "$2" ]; then
            echo "Error: Task ID required"
            echo "Usage: ./craft-api.sh delete-task TASK_ID"
            exit 1
        fi
        curl -s -X DELETE -H "$AUTH_HEADER" -H "Content-Type: application/json" \
            "$BASE_URL/tasks" \
            -d "{\"idsToDelete\": [\"$2\"]}" | jq
        ;;

    add-item)
        if [ -z "$2" ] || [ -z "$3" ]; then
            echo "Error: Collection ID and item JSON required"
            echo "Usage: ./craft-api.sh add-item COLLECTION_ID '{\"title\": \"Item\", \"properties\": {\"status\": \"Todo\"}}'"
            exit 1
        fi
        COLLECTION_ID="$2"
        ITEM_JSON="$3"
        curl -s -X POST -H "$AUTH_HEADER" -H "Content-Type: application/json" \
            "$BASE_URL/collections/$COLLECTION_ID/items" \
            -d "{\"items\": [$ITEM_JSON]}" | jq
        ;;

    update-item)
        if [ -z "$2" ] || [ -z "$3" ]; then
            echo "Error: Collection ID and item JSON required"
            echo "Usage: ./craft-api.sh update-item COLLECTION_ID '{\"id\": \"ITEM_ID\", \"properties\": {\"status\": \"Done\"}}'"
            exit 1
        fi
        COLLECTION_ID="$2"
        ITEM_JSON="$3"
        curl -s -X PUT -H "$AUTH_HEADER" -H "Content-Type: application/json" \
            "$BASE_URL/collections/$COLLECTION_ID/items" \
            -d "{\"itemsToUpdate\": [$ITEM_JSON]}" | jq
        ;;

    delete-items)
        if [ -z "$2" ] || [ -z "$3" ]; then
            echo "Error: Collection ID and item IDs required"
            echo "Usage: ./craft-api.sh delete-items COLLECTION_ID \"id1,id2,id3\""
            exit 1
        fi
        COLLECTION_ID="$2"
        # Convert comma-separated IDs to JSON array
        IDS_JSON=$(echo "$3" | tr ',' '\n' | jq -R . | jq -s .)
        curl -s -X DELETE -H "$AUTH_HEADER" -H "Content-Type: application/json" \
            "$BASE_URL/collections/$COLLECTION_ID/items" \
            -d "{\"idsToDelete\": $IDS_JSON}" | jq
        ;;

    create-folder)
        if [ -z "$2" ]; then
            echo "Error: Folder name required"
            echo "Usage: ./craft-api.sh create-folder \"Folder Name\" [parent_folder_id]"
            exit 1
        fi
        FOLDER_NAME="$2"
        if [ -n "$3" ]; then
            # Create nested folder
            curl -s -X POST -H "$AUTH_HEADER" -H "Content-Type: application/json" \
                "$BASE_URL/folders" \
                -d "{\"folders\": [{\"name\": \"$FOLDER_NAME\", \"parentFolderId\": \"$3\"}]}" | jq
        else
            # Create at root level
            curl -s -X POST -H "$AUTH_HEADER" -H "Content-Type: application/json" \
                "$BASE_URL/folders" \
                -d "{\"folders\": [{\"name\": \"$FOLDER_NAME\"}]}" | jq
        fi
        ;;

    help|--help|-h)
        show_help
        ;;

    *)
        echo "Unknown command: $1"
        show_help
        exit 1
        ;;
esac
