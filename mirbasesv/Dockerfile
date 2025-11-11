ARG RUNTIME_BASE_IMAGE="debian:bookworm-slim"

FROM thavlik/alignmentanalyzer-base:latest AS builder
WORKDIR /go/src/github.com/thavlik/alignmentanalyzer
COPY base/cmd base/cmd
COPY base/pkg base/pkg
COPY mirbasesv/cmd mirbasesv/cmd
COPY mirbasesv/pkg mirbasesv/pkg

WORKDIR /go/src/github.com/thavlik/alignmentanalyzer/mirbasesv/cmd
RUN cd /go/src/github.com/thavlik \
    && rm -rf mirbase \
    && git clone https://github.com/thavlik/mirbase.git \
    && cd /go/src/github.com/thavlik/alignmentanalyzer/mirbasesv/cmd \
    && GOOS=linux GOARCH=amd64 CGO_ENABLED=1 go build -tags "fts5" -o mirbasesv


FROM thavlik/mirbase:latest AS db


FROM ${RUNTIME_BASE_IMAGE}
ENV DB_PATH="/mirbase.sqlite"
COPY --from=db /mirbase.sqlite /mirbase.sqlite
COPY --from=builder /go/src/github.com/thavlik/alignmentanalyzer/mirbasesv/cmd/mirbasesv /usr/local/bin/mirbasesv
CMD ["mirbasesv"]
