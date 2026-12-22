export PATH := $(PATH):`go env GOPATH`/bin
export GO111MODULE=on
LDFLAGS := -s -w
NOWEB_TAG = $(shell [ ! -d web/wjs/dist ] || [ ! -d web/wjc/dist ] && echo ',noweb')
WJ_COMPAT_BASELINE_COUNT ?= 8
WJ_COMPAT_FLOOR_VERSION ?= 0.61.0

.PHONY: web web-ci wjs-web wjc-web wjs wjc e2e-compatibility-smoke e2e-compatibility e2e-compatibility-floor

all: env fmt web build

build: wjs wjc

env:
	@go version

web: wjs-web wjc-web

web-ci:
	cd web && npm ci && npm run lint:check --workspace wjs && npm run lint:check --workspace wjc && npm run test:unit && npm run build --workspace wjs && npm run build --workspace wjc

wjs-web:
	$(MAKE) -C web/wjs build

wjc-web:
	$(MAKE) -C web/wjc build

fmt:
	go fmt ./...

fmt-more:
	gofumpt -l -w .

gci:
	gci write -s standard -s default -s "prefix(github.com/hustwujing/wj/)" ./

vet:
	go vet -tags "$(NOWEB_TAG)" ./...

wjs:
	env CGO_ENABLED=0 go build -trimpath -ldflags "$(LDFLAGS)" -tags "wjs$(NOWEB_TAG)" -o bin/wjs ./cmd/wjs

wjc:
	env CGO_ENABLED=0 go build -trimpath -ldflags "$(LDFLAGS)" -tags "wjc$(NOWEB_TAG)" -o bin/wjc ./cmd/wjc

test: gotest

gotest:
	go test -tags "$(NOWEB_TAG)" -v --cover ./assets/...
	go test -tags "$(NOWEB_TAG)" -v --cover ./cmd/...
	go test -tags "$(NOWEB_TAG)" -v --cover ./client/...
	go test -tags "$(NOWEB_TAG)" -v --cover ./server/...
	go test -tags "$(NOWEB_TAG)" -v --cover ./pkg/...

e2e:
	./hack/run-e2e.sh

e2e-trace:
	DEBUG=true LOG_LEVEL=trace ./hack/run-e2e.sh

e2e-compatibility-smoke: build
	WJ_COMPAT_BASELINE_COUNT=1 ./hack/run-e2e-compatibility.sh

e2e-compatibility: build
	WJ_COMPAT_BASELINE_COUNT="$(WJ_COMPAT_BASELINE_COUNT)" ./hack/run-e2e-compatibility.sh

e2e-compatibility-floor: build
	WJ_COMPAT_BASELINE_VERSIONS="$(WJ_COMPAT_FLOOR_VERSION)" ./hack/run-e2e-compatibility.sh

e2e-compatibility-last-wjc:
	if [ ! -d "./lastversion" ]; then \
		TARGET_DIRNAME=lastversion ./hack/download.sh; \
	fi
	WJC_PATH="`pwd`/lastversion/wjc" ./hack/run-e2e.sh
	rm -r ./lastversion

e2e-compatibility-last-wjs:
	if [ ! -d "./lastversion" ]; then \
		TARGET_DIRNAME=lastversion ./hack/download.sh; \
	fi
	WJS_PATH="`pwd`/lastversion/wjs" ./hack/run-e2e.sh
	rm -r ./lastversion

alltest: vet gotest e2e
	
clean:
	rm -f ./bin/wjc
	rm -f ./bin/wjs
	rm -rf ./lastversion
	rm -rf ./.cache
	rm -rf ./.compat
