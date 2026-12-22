#!/bin/sh

SCRIPT=$(readlink -f "$0")
ROOT=$(unset CDPATH && cd "$(dirname "$SCRIPT")/.." && pwd)

# Check if ginkgo is available
if ! command -v ginkgo >/dev/null 2>&1; then
    echo "ginkgo not found, try to install..."
    go install github.com/onsi/ginkgo/v2/ginkgo@v2.23.4
fi

debug=false
if [ "x${DEBUG}" = "xtrue" ]; then
    debug=true
fi
logLevel=debug
if [ "${LOG_LEVEL}" ]; then
    logLevel="${LOG_LEVEL}"
fi

wjcPath=${ROOT}/bin/wjc
if [ "${WJC_PATH}" ]; then
    wjcPath="${WJC_PATH}"
fi
wjsPath=${ROOT}/bin/wjs
if [ "${WJS_PATH}" ]; then
    wjsPath="${WJS_PATH}"
fi
concurrency="16"
if [ "${CONCURRENCY}" ]; then
    concurrency="${CONCURRENCY}"
fi

ginkgo -nodes=${concurrency} --poll-progress-after=60s ${ROOT}/test/e2e -- -wjc-path=${wjcPath} -wjs-path=${wjsPath} -log-level=${logLevel} -debug=${debug}
