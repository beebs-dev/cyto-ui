#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
helm upgrade \
    --install \
    --namespace=aa \
    --create-namespace aa \
    -f scripts/deploy_values.yaml \
    chart/
