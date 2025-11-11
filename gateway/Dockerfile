ARG RUNTIME_BASE_IMAGE="alpine:3.22.0"

FROM thavlik/alignmentanalyzer-base:latest AS builder
COPY base/cmd base/cmd
COPY base/pkg base/pkg
COPY acidsync/pkg/api acidsync/pkg/api
WORKDIR /go/src/github.com/thavlik/alignmentanalyzer/gateway
COPY gateway/cmd cmd
COPY gateway/pkg pkg
WORKDIR /go/src/github.com/thavlik/alignmentanalyzer/gateway/cmd
RUN GOOS=linux GOARCH=amd64 CGO_ENABLED=0 go build -o gateway

FROM ${RUNTIME_BASE_IMAGE}
COPY --from=builder /go/src/github.com/thavlik/alignmentanalyzer/gateway/cmd/gateway /usr/local/bin
CMD ["gateway"]
