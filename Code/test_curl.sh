#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${BASE_URL:-http://localhost:8000/api}"
DEMO_EMAIL="${DEMO_EMAIL:-demo@example.com}"
DEMO_PASSWORD="${DEMO_PASSWORD:-password123}"

PASS_COUNT=0
FAIL_COUNT=0
TMP_BODY="$(mktemp)"
trap 'rm -f "$TMP_BODY"' EXIT

assert_status()
{
  local desc="$1"
  local expected_csv="$2"
  local actual="$3"

  IFS=',' read -r -a expected_list <<< "$expected_csv"
  for code in "${expected_list[@]}"; do
    if [ "$actual" = "$code" ]; then
      echo "[PASS] $desc (HTTP $actual)"
      PASS_COUNT=$((PASS_COUNT + 1))
      return 0
    fi
  done

  echo "[FAIL] $desc (expected HTTP $expected_csv, got HTTP $actual)"
  cat "$TMP_BODY" || true
  echo ""
  FAIL_COUNT=$((FAIL_COUNT + 1))
}

request()
{
  local method="$1"
  local path="$2"
  local token="${3:-}"
  local data="${4:-}"

  local args=(-sS -o "$TMP_BODY" -w "%{http_code}" -X "$method" -H "Accept: application/json")
  if [ -n "$token" ]; then
    args+=(-H "Authorization: Bearer $token")
  fi
  if [ -n "$data" ]; then
    args+=(-H "Content-Type: application/json" -d "$data")
  fi

  curl "${args[@]}" "${BASE_URL}${path}"
}

extract_id()
{
  sed -n 's/.*"id"[[:space:]]*:[[:space:]]*\([0-9][0-9]*\).*/\1/p' "$TMP_BODY" | head -n 1
}

extract_token()
{
  sed -n 's/.*"token"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$TMP_BODY" | head -n 1
}

echo "Sanctum Login & Token Checks"
echo "----------------------------"
STATUS=$(request "POST" "/login" "" "{\"email\":\"${DEMO_EMAIL}\",\"password\":\"${DEMO_PASSWORD}\"}")
assert_status "POST /login with valid demo credentials" "200" "$STATUS"
TOKEN="$(extract_token)"
if [ -z "$TOKEN" ]; then
  echo "[FAIL] Could not extract Sanctum token from /login response"
  cat "$TMP_BODY"
  exit 1
fi
INVALID_TOKEN="invalid-token-99999"

STATUS=$(request "POST" "/login" "" "{\"email\":\"${DEMO_EMAIL}\",\"password\":\"wrong-password\"}")
assert_status "POST /login with invalid credentials returns 401" "401" "$STATUS"

echo ""
echo "Books Endpoints"
echo "---------------"
STATUS=$(request "GET" "/books")
assert_status "GET /books" "200" "$STATUS"

STATUS=$(request "POST" "/books" "" '{"title":"Domain-Driven Design","author":"Eric Evans"}')
assert_status "POST /books (create)" "201" "$STATUS"
BOOK_ID="$(extract_id)"

STATUS=$(request "POST" "/books" "" '{"title":""}')
assert_status "POST /books validation failure returns 422" "422" "$STATUS"

STATUS=$(request "GET" "/books/${BOOK_ID}")
assert_status "GET /books/{id}" "200" "$STATUS"

STATUS=$(request "GET" "/books/999999")
assert_status "GET /books/{id} missing returns 404" "404" "$STATUS"

STATUS=$(request "GET" "/books/search?q=Domain")
assert_status "GET /books/search?q=..." "200" "$STATUS"

STATUS=$(request "PUT" "/books/${BOOK_ID}" "" '{"title":"Domain-Driven Design (Updated)"}')
assert_status "PUT /books/{id}" "200" "$STATUS"

echo ""
echo "Protected Loans Endpoints"
echo "-------------------------"
# Missing token (401)
STATUS=$(request "POST" "/loans" "" "{\"book_id\":${BOOK_ID},\"user_id\":1}")
assert_status "POST /loans with missing token -> 401" "401" "$STATUS"

STATUS=$(request "PUT" "/loans/1/return" "")
assert_status "PUT /loans/{id}/return with missing token -> 401" "401" "$STATUS"

STATUS=$(request "GET" "/loans/user/1" "")
assert_status "GET /loans/user/{id} with missing token -> 401" "401" "$STATUS"

STATUS=$(request "DELETE" "/loans/1" "")
assert_status "DELETE /loans/{id} with missing token -> 401" "401" "$STATUS"

# Invalid token (401)
STATUS=$(request "POST" "/loans" "$INVALID_TOKEN" "{\"book_id\":${BOOK_ID},\"user_id\":1}")
assert_status "POST /loans with invalid token -> 401" "401" "$STATUS"

STATUS=$(request "PUT" "/loans/1/return" "$INVALID_TOKEN")
assert_status "PUT /loans/{id}/return with invalid token -> 401" "401" "$STATUS"

STATUS=$(request "GET" "/loans/user/1" "$INVALID_TOKEN")
assert_status "GET /loans/user/{id} with invalid token -> 401" "401" "$STATUS"

STATUS=$(request "DELETE" "/loans/1" "$INVALID_TOKEN")
assert_status "DELETE /loans/{id} with invalid token -> 401" "401" "$STATUS"

# Valid token
STATUS=$(request "POST" "/loans" "$TOKEN" "{\"book_id\":${BOOK_ID},\"user_id\":1}")
assert_status "POST /loans with valid token" "201" "$STATUS"
LOAN_ID="$(extract_id)"

STATUS=$(request "POST" "/loans" "$TOKEN" '{"book_id":999999,"user_id":1}')
assert_status "POST /loans with non-existent book_id returns 422" "422" "$STATUS"

STATUS=$(request "PUT" "/loans/${LOAN_ID}/return" "$TOKEN")
assert_status "PUT /loans/{id}/return with valid token" "200" "$STATUS"

STATUS=$(request "GET" "/loans/user/1" "$TOKEN")
assert_status "GET /loans/user/{id} with valid token" "200" "$STATUS"

STATUS=$(request "DELETE" "/loans/${LOAN_ID}" "$TOKEN")
assert_status "DELETE /loans/{id} on returned loan -> 400" "400" "$STATUS"

echo ""
echo "Delete Book & Logout"
echo "--------------------"
STATUS=$(request "DELETE" "/books/${BOOK_ID}" "")
assert_status "DELETE /books/{id}" "200" "$STATUS"

STATUS=$(request "POST" "/logout" "$TOKEN")
assert_status "POST /logout revokes token" "200" "$STATUS"

STATUS=$(request "GET" "/loans/user/1" "$TOKEN")
assert_status "GET /loans/user/{id} after logout returns 401" "401" "$STATUS"

echo ""
echo "Final Results"
echo "-------------"
echo "${PASS_COUNT} passed, ${FAIL_COUNT} failed"
[ "$FAIL_COUNT" -eq 0 ]
