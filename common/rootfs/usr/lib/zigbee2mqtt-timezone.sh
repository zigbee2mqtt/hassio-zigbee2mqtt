#!/usr/bin/env bash

set_timezone() {
    if [ -n "${TZ:-}" ]; then
        return
    fi

    local detected_timezone
    detected_timezone="$(bashio::supervisor.timezone 2>/dev/null || true)"
    if [ -n "${detected_timezone:-}" ]; then
        export TZ="${detected_timezone}"
    fi
}
