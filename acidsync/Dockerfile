ARG RUNTIME_BASE_IMAGE="alpine:3.22.0"

FROM thavlik/alignmentanalyzer-base:latest AS builder
COPY base/cmd base/cmd
COPY base/pkg base/pkg
WORKDIR /go/src/github.com/thavlik/alignmentanalyzer/acidsync
COPY acidsync/cmd cmd
COPY acidsync/pkg pkg
WORKDIR /go/src/github.com/thavlik/alignmentanalyzer/acidsync/cmd
RUN GOOS=linux GOARCH=amd64 CGO_ENABLED=0 go build -o acidsync

FROM ${RUNTIME_BASE_IMAGE}
COPY --from=builder /go/src/github.com/thavlik/alignmentanalyzer/acidsync/cmd/acidsync /usr/local/bin
CMD ["acidsync"]
