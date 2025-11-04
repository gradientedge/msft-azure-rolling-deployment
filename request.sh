#!/usr/bin/env bash
# Config (override via env)
if [[ -n "$ENDPOINT" ]]; then
  ENDPOINT="https://${ENDPOINT}"
  echo "ENDPOINT to: ${ENDPOINT}"
else
  echo "Error: Could not retrieve Function App endpoint, using configured value: ${ENDPOINT}"
  exit 1
fi

result=()

measure() {
  local path="$1"
  uri="${ENDPOINT}${path}"
  echo "Measuring request timings for ${uri}"
  result=()
  while IFS= read -r line; do
    result+=("$line")
  done < <(
    curl -s -D - -o /dev/null -w "request_time: %{time_total}\n" "$uri" |
      awk -v IGNORECASE=1 '/^(traceparent:|request_time:|HTTP)/ {print $2}'
  )
}
measure "/api/http-with-keyvault-prewarm"
echo "$(date) | http-with-keyvault-prewarm | ${result[0]} | ${result[1]} | ${result[2]} |" >>request.log
