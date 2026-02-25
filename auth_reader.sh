#!/bin/sh
# auth_reader.sh
# Read authentication token from a .env file and export as BHASHINI_TOKEN.
# Usage (from other scripts):
#   . /path/to/auth_reader.sh
#   # then use Authorization header in curl: -H "Authorization: Bearer $BHASHINI_TOKEN"

# Default env file (relative to script location). Can be overridden by setting AUTH_ENV_FILE.
ENV_FILE=${AUTH_ENV_FILE:-$(dirname "$0")/.env}

if [ ! -f "$ENV_FILE" ]; then
  echo "Warning: env file not found: $ENV_FILE" >&2
else
  # Read common token keys. We support BHASHINI_TOKEN, AUTH_TOKEN, TOKEN, API_TOKEN.
  # Lines in .env like: KEY=VALUE or KEY="VALUE" or KEY='VALUE'
  _read_value() {
    key="$1"
    # Find last non-commented matching key (so overrides in file work)
    grep -E "^[[:space:]]*${key}[[:space:]]*=" "$ENV_FILE" | tail -n 1 | sed -E 's/^[^=]*=[[:space:]]*//; s/^\"//; s/\"$//; s/^'\''//; s/'\''$//'
  }

  for k in BHASHINI_TOKEN AUTH_TOKEN TOKEN API_TOKEN; do
    v=$(_read_value "$k")
    if [ -n "$v" ]; then
      export BHASHINI_TOKEN="$v"
      break
    fi
  done

  if [ -z "${BHASHINI_TOKEN:-}" ]; then
    echo "Warning: no token found in $ENV_FILE (checked BHASHINI_TOKEN, AUTH_TOKEN, TOKEN, API_TOKEN)" >&2
  fi
fi

# Helper function to print an Authorization header value (useful for embedding in curl)
auth_header() {
  if [ -z "${BHASHINI_TOKEN:-}" ]; then
    echo ""; return 1
  fi
  printf 'Authorization: Bearer %s' "$BHASHINI_TOKEN"
}


