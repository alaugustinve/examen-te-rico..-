#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   ./scripts/commit_hito.sh <hito-number> <evidence-file> "Commit message summary"
# Example:
#   ./scripts/commit_hito.sh 1 evidence/hito1_vuln_confirmed.txt "kernel vulnerable confirmado"

HITO="$1"
EVIDENCE="$2"
SUMMARY="$3"

if [ -z "${HITO}" ] || [ -z "${EVIDENCE}" ] || [ -z "${SUMMARY}" ]; then
  echo "Usage: $0 <hito-number> <evidence-file> \"Commit message summary\""
  exit 2
fi

if [ ! -f "${EVIDENCE}" ]; then
  echo "Evidence file not found: ${EVIDENCE}"
  exit 3
fi

# Ensure git identity
GIT_NAME=$(git config user.name || true)
GIT_EMAIL=$(git config user.email || true)
if [ -z "${GIT_NAME}" ] || [ -z "${GIT_EMAIL}" ]; then
  echo "Git identity not set. Configure it now:"
  echo "  git config user.name \"TuNombre TuApellido\""
  echo "  git config user.email \"tu@email.com\""
  exit 4
fi

DATE=$(date -u +%Y-%m-%dT%H:%M:%SZ)
COMMIT_MSG="hito-${HITO}: ${SUMMARY} - ${DATE}"
TAG_NAME="hito-${HITO}"

git add "${EVIDENCE}"
git commit -m "${COMMIT_MSG}"
git tag -a "${TAG_NAME}" -m "${COMMIT_MSG}"

echo "Committed and tagged ${TAG_NAME}. To push run:" 
echo "  git push origin HEAD --tags"
