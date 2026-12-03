#!/usr/bin/env bash
# Decision checks for release signing. Does not invoke Gradle.

set -euo pipefail

unset GITHUB_STEP_SUMMARY

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RELEASE="${ROOT}/scripts/android-release.sh"
ERR="$(mktemp)"
trap 'rm -f "${ERR}"' EXIT

assert_status() {
	local expected="$1"
	shift
	local out code
	set +e
	out="$(
		env -u AGENA_KEYSTORE_FILE \
			-u AGENA_KEYSTORE_BASE64 \
			-u AGENA_KEYSTORE_PASSWORD \
			-u AGENA_KEY_ALIAS \
			-u AGENA_KEY_PASSWORD \
			"$@" \
			bash "${RELEASE}" status 2>"${ERR}"
	)"
	code=$?
	set -e
	if [[ "${code}" -ne "${expected}" ]]; then
		printf 'expected exit %s, got %s\n' "${expected}" "${code}" >&2
		printf 'stdout: %s\n' "${out}" >&2
		printf 'stderr: %s\n' "$(cat "${ERR}")" >&2
		exit 1
	fi
	printf '%s\n' "${out}"
}

out="$(assert_status 0)"
printf '%s\n' "${out}" | grep -F -q "unsigned"

assert_status 1 AGENA_KEY_ALIAS=only >/dev/null

b64="$(printf 'hello' | base64 | tr -d '\n')"
assert_status 1 AGENA_KEYSTORE_BASE64="${b64}" >/dev/null

assert_status 1 \
	AGENA_KEYSTORE_FILE=/no/such/agena-keystore.p12 \
	AGENA_KEYSTORE_PASSWORD=p \
	AGENA_KEY_ALIAS=a \
	AGENA_KEY_PASSWORD=k >/dev/null

out="$(
	assert_status 0 \
		AGENA_KEYSTORE_BASE64="${b64}" \
		AGENA_KEYSTORE_PASSWORD=p \
		AGENA_KEY_ALIAS=a \
		AGENA_KEY_PASSWORD=k
)"
printf '%s\n' "${out}" | grep -F -q "will be signed"
if printf '%s\n' "${out}" | grep -F -q "unsigned"; then
	printf 'signed status also reported unsigned\n' >&2
	exit 1
fi

tmp="$(mktemp)"
printf 'x' >"${tmp}"
out="$(
	assert_status 0 \
		AGENA_KEYSTORE_FILE="${tmp}" \
		AGENA_KEYSTORE_BASE64="${b64}" \
		AGENA_KEYSTORE_PASSWORD=p \
		AGENA_KEY_ALIAS=a \
		AGENA_KEY_PASSWORD=k
)"
rm -f "${tmp}"
printf '%s\n' "${out}" | grep -F -q "will be signed"

printf 'signing configuration checks passed\n'
