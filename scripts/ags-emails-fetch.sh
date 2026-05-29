#!/bin/bash

CACHE_FILE="${HOME}/.cache/ags/unread-emails.json"
mkdir -p "$(dirname "$CACHE_FILE")"


himalaya envelope list --folder INBOX -o json "not flag seen" > "$CACHE_FILE"