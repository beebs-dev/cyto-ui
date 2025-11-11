#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
docker run \
    --rm \
    -it \
    -v ./code:/code \
    swipl:latest \
        swipl \
        -g run_tests \
        -t halt \
        code/omt_test.pl
