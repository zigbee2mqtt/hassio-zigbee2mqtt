#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../rootfs/usr/lib/zigbee2mqtt-timezone.sh"

timezone_api_calls_file="$(mktemp)"
trap 'rm -f "$timezone_api_calls_file"' EXIT

bashio::supervisor.timezone() {
    timezone_api_calls=$(($(cat "$timezone_api_calls_file") + 1))
    printf '%s' "$timezone_api_calls" > "$timezone_api_calls_file"

    if [ "${SUPERVISOR_TIMEZONE_RESULT:-}" = "forbidden" ]; then
        echo "ERROR: Unable to access the API, forbidden" >&2
        return 1
    fi

    printf '%s' "${SUPERVISOR_TIMEZONE_RESULT:-}"
}

assert_equal() {
    local expected="$1"
    local actual="$2"
    local message="$3"

    if [ "$expected" != "$actual" ]; then
        printf 'FAIL: %s (expected %q, got %q)\n' "$message" "$expected" "$actual" >&2
        exit 1
    fi
}

# Existing Supervisor injection must take precedence over Bashio lookup.
unset TZ
export TZ="Europe/Warsaw"
printf '0' > "$timezone_api_calls_file"
SUPERVISOR_TIMEZONE_RESULT="America/New_York"
set_timezone
assert_equal "Europe/Warsaw" "${TZ:-}" "existing TZ should be preserved"
assert_equal "0" "$(cat "$timezone_api_calls_file")" "existing TZ should not call timezone API"

# Bashio lookup is used only when TZ is unset.
unset TZ
SUPERVISOR_TIMEZONE_RESULT="Europe/London"
printf '0' > "$timezone_api_calls_file"
set_timezone
assert_equal "Europe/London" "${TZ:-}" "timezone API result should be exported"
assert_equal "1" "$(cat "$timezone_api_calls_file")" "timezone API should be called once"

# An empty or failed API result must not overwrite TZ with an empty value.
unset TZ
SUPERVISOR_TIMEZONE_RESULT=""
printf '0' > "$timezone_api_calls_file"
set_timezone
assert_equal "" "${TZ:-}" "empty API result should leave TZ unset"
assert_equal "1" "$(cat "$timezone_api_calls_file")" "empty API result should call timezone API once"

unset TZ
SUPERVISOR_TIMEZONE_RESULT="forbidden"
printf '0' > "$timezone_api_calls_file"
set_timezone
assert_equal "" "${TZ:-}" "403-style API failure should leave TZ unset"
assert_equal "1" "$(cat "$timezone_api_calls_file")" "failed API result should call timezone API once"

printf 'PASS: timezone entrypoint tests\n'
