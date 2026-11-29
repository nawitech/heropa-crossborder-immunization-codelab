#!/usr/bin/env bash
# Loads the facility, the CHW and the nurse into the FHIR server, and keeps
# checking, because the server may come back empty after a reset.
#
# The two people get a Practitioner each, carrying their Keycloak id under the
# identifier system the gateway resolves callers by, and a PractitionerRole in
# the same facility. A shared CareTeam ties them together. Writes go straight
# to HAPI on the compose network, past the gateway.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FHIR="${FHIR_BASE_URL:-http://hapi-fhir:8080/fhir}"
KC="${KC_URL:-http://keycloak:8081/keycloak}"
REALM="ohs-player"
KC_ID_SYSTEM="http://ohs.dev/identifiers/keycloak-user-id"
ROLE_SYSTEM="http://terminology.hl7.org/CodeSystem/practitioner-role"
TEAM_SYSTEM="http://terminology.hl7.org/CodeSystem/care-team-roles"
ORG="seed-org-ndumberi-health"
FACILITY="seed-loc-facility-ndumberi-hc"
CARE_TEAM="lab-careteam"

# username | given | family | role code. The Practitioner id is the username.
PEOPLE=(
  "chw|Vilay|CHW|community-health-worker"
  "nurse|Chanthason|Nurse|nurse"
)

put() {
    local code
    code=$(curl -s -o /dev/null -w '%{http_code}' -X PUT "$FHIR/$1/$2" \
        -H 'Content-Type: application/fhir+json' --data-binary "$3")
    [[ "$code" =~ ^2 ]] || { echo "failed: $1/$2 -> HTTP $code" >&2; return 1; }
}

seed() {
    curl -sf -X POST "$FHIR" -H 'Content-Type: application/fhir+json' \
        --data-binary @"$HERE/fhir-seed.json" -o /dev/null || return 1
    local token
    token="$(curl -s -X POST "$KC/realms/master/protocol/openid-connect/token" \
        -d grant_type=password -d client_id=admin-cli \
        -d "username=${KEYCLOAK_ADMIN_USERNAME:-admin}" \
        -d "password=${KEYCLOAK_ADMIN_PASSWORD:?}" \
        | python3 -c 'import json,sys; print(json.load(sys.stdin).get("access_token",""))')"
    [[ -n "$token" ]] || return 1
    local members=() row username given family role uid
    for row in "${PEOPLE[@]}"; do
        IFS='|' read -r username given family role <<<"$row"
        uid="$(curl -s -H "Authorization: Bearer $token" \
            "$KC/admin/realms/$REALM/users?username=$username&exact=true" \
            | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d[0]["id"] if d else "")')"
        [[ -n "$uid" ]] || { echo "$username is not in the realm yet" >&2; return 1; }
        put Practitioner "$username" "{\"resourceType\":\"Practitioner\",\"id\":\"$username\",\"active\":true,\"identifier\":[{\"system\":\"$KC_ID_SYSTEM\",\"value\":\"$uid\"}],\"name\":[{\"use\":\"official\",\"family\":\"$family\",\"given\":[\"$given\"]}]}" || return 1
        put PractitionerRole "$username-role" "{\"resourceType\":\"PractitionerRole\",\"id\":\"$username-role\",\"active\":true,\"practitioner\":{\"reference\":\"Practitioner/$username\"},\"organization\":{\"reference\":\"Organization/$ORG\"},\"location\":[{\"reference\":\"Location/$FACILITY\"}],\"code\":[{\"coding\":[{\"system\":\"$ROLE_SYSTEM\",\"code\":\"$role\"}]}]}" || return 1
        members+=("{\"role\":[{\"coding\":[{\"system\":\"$TEAM_SYSTEM\",\"code\":\"$role\"}]}],\"member\":{\"reference\":\"Practitioner/$username\"}}")
    done
    put CareTeam "$CARE_TEAM" "{\"resourceType\":\"CareTeam\",\"id\":\"$CARE_TEAM\",\"status\":\"active\",\"name\":\"Lomaru District Health Center team\",\"managingOrganization\":[{\"reference\":\"Organization/$ORG\"}],\"participant\":[$(IFS=,; echo "${members[*]}")]}"
}

while true; do
    if curl -sf -o /dev/null "$FHIR/metadata" && curl -sf -o /dev/null "$KC/realms/$REALM/.well-known/openid-configuration"; then
        if ! curl -sf -o /dev/null "$FHIR/CareTeam/$CARE_TEAM"; then
            if seed; then echo "Seeded the facility, the CHW and the nurse"; else echo "Seeding failed, will try again" >&2; fi
        fi
        sleep 20
    else
        sleep 5
    fi
done
