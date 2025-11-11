#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
helm upgrade \
    --namespace=traefik \
    --create-namespace traefik \
    -f values.yaml \
    traefik/traefik
