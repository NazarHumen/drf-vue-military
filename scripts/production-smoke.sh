#!/usr/bin/env bash
set -euo pipefail

base_url=${1:?Usage: bash scripts/production-smoke.sh BASE_URL}
base_url=${base_url%/}

check_endpoint() {
    local path=$1 expected_type=$2 response

    printf 'Checking %s\n' "$path"
    response=$(curl --silent --show-error --fail \
        --connect-timeout 5 --max-time 10 \
        --retry 5 --retry-delay 2 --retry-connrefused \
        --header "Accept: $expected_type" \
        --output /dev/null --write-out '%{http_code} %{content_type}' \
        "$base_url$path")

    if [[ ${response%%;*} != "200 $expected_type" ]]; then
        printf 'Expected HTTP 200 and %s for %s, got %s\n' \
            "$expected_type" "$path" "$response" >&2
        return 1
    fi
}

check_endpoint / text/html
check_endpoint /api/v1/catalog/all/ application/json
check_endpoint /static/deps/css/bootstrap/bootstrap.min.css text/css
check_endpoint /static/deps/js/base/main.js application/javascript
