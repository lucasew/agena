#!/usr/bin/env bash
# Build a release APK or AAB. Signs when the AGENA_* variables are complete.
# With none of them set, the release is unsigned (F-Droid and local builds).
# A partial set fails and names the missing variables. No alias is assumed.

set -euo pipefail

cd "$(dirname "$0")/.."

AGENA_KEYSTORE_TMP=""

cleanup() {
	if [[ -n "${AGENA_KEYSTORE_TMP}" ]]; then
		rm -f "${AGENA_KEYSTORE_TMP}"
	fi
}
trap cleanup EXIT

note() {
	printf '%s\n' "$1"
	if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
		printf '%s\n' "$1" >>"${GITHUB_STEP_SUMMARY}"
	fi
}

die() {
	printf '%s\n' "$1" >&2
	if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
		printf '%s\n' "$1" >>"${GITHUB_STEP_SUMMARY}"
	fi
	exit 1
}

filled() {
	[[ -n "${1:-}" ]]
}

prepare_signing() {
	local file_set=0 pass_set=0 alias_set=0 keypass_set=0 b64_set=0
	filled "${AGENA_KEYSTORE_FILE:-}" && file_set=1
	filled "${AGENA_KEYSTORE_PASSWORD:-}" && pass_set=1
	filled "${AGENA_KEY_ALIAS:-}" && alias_set=1
	filled "${AGENA_KEY_PASSWORD:-}" && keypass_set=1
	filled "${AGENA_KEYSTORE_BASE64:-}" && b64_set=1

	if [[ "${file_set}${pass_set}${alias_set}${keypass_set}${b64_set}" == "00000" ]]; then
		note "AGENA signing variables are unset. Building an unsigned release. F-Droid and local builds do this on purpose."
		return 0
	fi

	local -a missing=()
	[[ "${pass_set}" -eq 1 ]] || missing+=("AGENA_KEYSTORE_PASSWORD")
	[[ "${alias_set}" -eq 1 ]] || missing+=("AGENA_KEY_ALIAS")
	[[ "${keypass_set}" -eq 1 ]] || missing+=("AGENA_KEY_PASSWORD")
	if [[ "${file_set}" -eq 0 && "${b64_set}" -eq 0 ]]; then
		missing+=("AGENA_KEYSTORE_FILE or AGENA_KEYSTORE_BASE64")
	fi
	if [[ "${#missing[@]}" -gt 0 ]]; then
		die "Release signing is incomplete. Missing: ${missing[*]}. Set every signing variable, or unset them all to build unsigned."
	fi

	if [[ "${file_set}" -eq 0 ]]; then
		umask 077
		AGENA_KEYSTORE_TMP="$(mktemp "${TMPDIR:-/tmp}/agena-keystore.XXXXXX.p12")"
		if ! printf '%s' "${AGENA_KEYSTORE_BASE64}" | base64 -d >"${AGENA_KEYSTORE_TMP}"; then
			die "AGENA_KEYSTORE_BASE64 is not valid base64."
		fi
		if [[ ! -s "${AGENA_KEYSTORE_TMP}" ]]; then
			die "AGENA_KEYSTORE_BASE64 decoded to an empty file."
		fi
		export AGENA_KEYSTORE_FILE="${AGENA_KEYSTORE_TMP}"
	fi

	if [[ ! -f "${AGENA_KEYSTORE_FILE}" ]]; then
		die "AGENA_KEYSTORE_FILE does not exist: ${AGENA_KEYSTORE_FILE}"
	fi
	if [[ ! -s "${AGENA_KEYSTORE_FILE}" ]]; then
		die "AGENA_KEYSTORE_FILE is empty: ${AGENA_KEYSTORE_FILE}"
	fi

	local keystore_dir keystore_base
	keystore_dir="$(cd "$(dirname "${AGENA_KEYSTORE_FILE}")" && pwd)"
	keystore_base="$(basename "${AGENA_KEYSTORE_FILE}")"
	export AGENA_KEYSTORE_FILE="${keystore_dir}/${keystore_base}"

	note "Release signing variables are set. The release artifact will be signed."
}

usage() {
	printf '%s\n' "Usage: $0 status|apk|bundle [gradle args...]" >&2
	exit 2
}

main() {
	local cmd="${1:-}"
	if [[ $# -gt 0 ]]; then
		shift
	fi

	case "${cmd}" in
	status)
		prepare_signing
		;;
	apk)
		prepare_signing
		flock .gradle.lock ./gradlew --no-daemon assembleRelease "$@"
		;;
	bundle)
		prepare_signing
		flock .gradle.lock ./gradlew --no-daemon bundleRelease "$@"
		;;
	*)
		usage
		;;
	esac
}

main "$@"
