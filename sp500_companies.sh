#!/usr/bin/env bash

set -euo pipefail

DEFAULT_CSV_URL="https://raw.githubusercontent.com/datasets/s-and-p-500-companies/refs/heads/main/data/constituents.csv"
CSV_SOURCE="${1:-$DEFAULT_CSV_URL}"
TEMP_FILE=""

cleanup() {
  if [[ -n "$TEMP_FILE" && -f "$TEMP_FILE" ]]; then
    rm -f "$TEMP_FILE"
  fi
}
trap cleanup EXIT

if [[ "$CSV_SOURCE" =~ ^https?:// ]]; then
  if ! command -v curl >/dev/null 2>&1; then
    echo "Error: curl is required to download the CSV." >&2
    exit 1
  fi

  TEMP_FILE="$(mktemp)"
  curl \
    --fail \
    --silent \
    --show-error \
    --location \
    --retry 3 \
    --retry-delay 1 \
    "$CSV_SOURCE" \
    --output "$TEMP_FILE"
  CSV_FILE="$TEMP_FILE"
else
  CSV_FILE="$CSV_SOURCE"
fi

if [[ ! -r "$CSV_FILE" ]]; then
  echo "Error: cannot read CSV source: $CSV_SOURCE" >&2
  exit 1
fi

# Prefix each row with its numeric founding year, sort by that hidden field,
# then print only the requested columns as tab-separated values.
awk '
function parse_csv(line, fields,    i, ch, next_ch, quoted, count, value) {
  delete fields
  count = 1
  value = ""
  quoted = 0

  for (i = 1; i <= length(line); i++) {
    ch = substr(line, i, 1)

    if (quoted) {
      if (ch == "\"") {
        next_ch = substr(line, i + 1, 1)
        if (next_ch == "\"") {
          value = value "\""
          i++
        } else {
          quoted = 0
        }
      } else {
        value = value ch
      }
    } else {
      if (ch == "\"") {
        quoted = 1
      } else if (ch == ",") {
        fields[count++] = value
        value = ""
      } else if (ch != "\r") {
        value = value ch
      }
    }
  }

  fields[count] = value
  return count
}

NR == 1 {
  field_count = parse_csv($0, header)

  for (i = 1; i <= field_count; i++) {
    if (header[i] == "Security") company_column = i
    if (header[i] == "Headquarters Location") location_column = i
    if (header[i] == "Founded") founded_column = i
  }

  if (!company_column || !location_column || !founded_column) {
    print "Error: expected CSV columns were not found." > "/dev/stderr"
    exit 2
  }

  next
}

{
  parse_csv($0, row)
  company = row[company_column]
  location = row[location_column]
  founded = row[founded_column]

  # Some values contain notes such as "2013 (1888)". The first four-digit
  # value represents the founding year used for sorting and output.
  if (match(founded, /[0-9][0-9][0-9][0-9]/)) {
    year = substr(founded, RSTART, RLENGTH)
  } else {
    next
  }

  gsub(/\t/, " ", company)
  gsub(/\t/, " ", location)

  printf "%s\t%s\t%s\n", year, company, location
}
' "$CSV_FILE" \
  | LC_ALL=C sort -t $'\t' -k1,1n -k2,2 \
  | awk -F '\t' 'BEGIN { print "Company Name\tLocation\tFounding Year" } { print $2 "\t" $3 "\t" $1 }'
