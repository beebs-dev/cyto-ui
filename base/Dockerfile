FROM golang:1.24.4 AS builder

WORKDIR /go/src/github.com/thavlik
RUN git clone https://github.com/thavlik/mirbase.git

WORKDIR /go/src/github.com/thavlik/alignmentanalyzer
COPY go.mod .
COPY go.sum .
RUN go mod download


