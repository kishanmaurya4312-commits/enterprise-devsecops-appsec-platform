#!/usr/bin/env bash
set -euo pipefail

# Enterprise Supply Chain Pipeline: Syft SBOM + Trivy Gate + Cosign Sign & Verify
IMAGE_REF="${1:?Usage: $0 <acr-registry/image:tag>}"
mkdir -p reports

echo "[1/4] Generating CycloneDX & SPDX SBOM with Syft..."
syft "$IMAGE_REF" -o cyclonedx-json=reports/image.sbom.json

echo "[2/4] Scanning container image with Trivy (Blocking on Critical/High)..."
trivy image --severity CRITICAL,HIGH --exit-code 1 --ignore-unfixed "$IMAGE_REF"

echo "[3/4] Signing container image with Cosign (OIDC Keyless)..."
cosign sign --yes "$IMAGE_REF"

echo "[4/4] Verifying Cosign signature before AKS admission..."
cosign verify \
  --certificate-identity-regexp="https://github.com/kishanmaurya4312-commits/.*" \
  --certificate-oidc-issuer="https://token.actions.githubusercontent.com" \
  "$IMAGE_REF"

echo "Supply-chain security gate passed and image signed: $IMAGE_REF"
