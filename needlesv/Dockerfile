ARG RUNTIME_BASE_IMAGE="debian:bookworm-slim"

FROM thavlik/alignmentanalyzer-base:latest AS builder
COPY base/cmd base/cmd
COPY base/pkg base/pkg
COPY acidsync/pkg/api acidsync/pkg/api
WORKDIR /go/src/github.com/thavlik/alignmentanalyzer/needlesv
COPY needlesv/cmd cmd
COPY needlesv/pkg pkg
WORKDIR /go/src/github.com/thavlik/alignmentanalyzer/needlesv/cmd
RUN GOOS=linux GOARCH=amd64 CGO_ENABLED=0 go build -o needlesv

FROM ${RUNTIME_BASE_IMAGE}
RUN apt-get update \
    && apt-get install -y emboss \
    && apt-get clean
COPY --from=builder /go/src/github.com/thavlik/alignmentanalyzer/needlesv/cmd/needlesv /usr/local/bin
CMD ["needlesv"]
