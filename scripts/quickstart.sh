#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="280"
SKILL_SLUG="uxd-empty-loading-error-states"
REPO_URL="https://github.com/vbc-official/uxd-empty-loading-error-states.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Screen / Component Scope" "Target view, widget, or async workflow being specified."
  printf '  - %s: %s\n' "Failure & Latency Modes" "Expected network timeouts, 403 permission errors, 404 missing resources, validation errors, and rate limits."
  printf '  - %s: %s\n' "Empty Scenarios" "Distinction between first-time user onboarding, user-cleared lists, and zero-match search/filters."
  printf '  - %s: %s\n' "Recovery Capabilities" "Available actions such as retry, undo, clear filters, request access, or offline queue."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] 5-state UI matrix (Ideal, Empty-First, Empty-Filtered, Loading, Error) for every target view."
  printf '%s\n' "2. [ ] Skeleton layout specs with exact dimensions matching loaded components."
  printf '%s\n' "3. [ ] Microcopy and CTA mapping for 403, 404, 500, offline, and timeout scenarios."
  printf '%s\n' "4. [ ] Accessibility checklist covering aria-live, aria-busy, and focus preservation on retry."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
