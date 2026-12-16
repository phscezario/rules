#!/usr/bin/env bash
# Packs the npm config packages and the .NET standards package into artifacts/.
# Usage: ./tooling/scripts/pack-local.sh [output-dir]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
OUTPUT="${1:-${ROOT}/artifacts}"
NPM_OUTPUT="${OUTPUT}/npm"
NUGET_OUTPUT="${OUTPUT}/nuget"

mkdir -p "${NPM_OUTPUT}" "${NUGET_OUTPUT}"

for package in eslint-config prettier-config stylelint-config commitlint-config; do
  echo "Packing npm package ${package}..."
  (
    cd "${ROOT}/tooling/packages/${package}"
    npm pack --pack-destination "${NPM_OUTPUT}" >/dev/null
  )
done

echo "Packing NuGet package Phscezario.Engineering..."
dotnet pack "${ROOT}/tooling/dotnet/Phscezario.Engineering/Phscezario.Engineering.csproj" \
  -c Release -o "${NUGET_OUTPUT}" -v minimal

echo ""
echo "npm tarballs: ${NPM_OUTPUT}"
echo "NuGet package: ${NUGET_OUTPUT}"
