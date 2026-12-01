# shellcheck shell=bash
# Helpers shared by cups-selftest and cups-updater.

readonly OPTIONS_FILE=/data/options.json
readonly SUPERVISOR_API=http://supervisor
readonly SELFTEST_RESULT=/data/selftest.json
readonly SELFTEST_ENTITY=sensor.cups_selftest

# Value of an app option, empty when unset.
option() {
    jq -r --arg key "$1" 'if has($key) then .[$key] | tostring else empty end' \
        "${OPTIONS_FILE}" 2> /dev/null
}

# POST JSON to the Supervisor API (which also proxies Home Assistant under /core/api).
supervisor_post() {
    curl -s -f -o /dev/null -m 30 -X POST \
        -H "Authorization: Bearer ${SUPERVISOR_TOKEN}" \
        -H "Content-Type: application/json" \
        -d "$2" "${SUPERVISOR_API}$1"
}

# HTTP status of a GET to the Supervisor API.
supervisor_status() {
    curl -s -o /dev/null -m 30 -w '%{http_code}' \
        -H "Authorization: Bearer ${SUPERVISOR_TOKEN}" "${SUPERVISOR_API}$1"
}

# A notification in Home Assistant, and a push when notify_service is set.
notify() {
    local title message service payload
    title="$(option notify_title)"
    title="${title:-HA-Cups-Print}"
    message="$1"
    payload="$(jq -n -c --arg t "${title}" --arg m "${message}" \
        '{title: $t, message: $m, notification_id: "ha_cups_print"}')"
    supervisor_post /core/api/services/persistent_notification/create "${payload}" \
        || bashio::log.warning "Could not create the notification in Home Assistant"
    service="$(option notify_service)"
    if [ -n "${service}" ]; then
        payload="$(jq -n -c --arg t "${title}" --arg m "${message}" '{title: $t, message: $m}')"
        supervisor_post "/core/api/services/${service%%.*}/${service#*.}" "${payload}" \
            || bashio::log.warning "Could not send the notification via ${service}"
    fi
}

# Send the last self-test result to Home Assistant as sensor.cups_selftest.
publish_selftest() {
    [ -s "${SELFTEST_RESULT}" ] || return 1
    curl -s -f -o /dev/null -m 30 -X POST \
        -H "Authorization: Bearer ${SUPERVISOR_TOKEN}" \
        -H "Content-Type: application/json" \
        --data @"${SELFTEST_RESULT}" \
        "${SUPERVISOR_API}/core/api/states/${SELFTEST_ENTITY}"
}
