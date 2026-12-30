# Multi-stage static musl build for Nomancry services on distroless:nonroot.
# Build from a multi-repo staging context containing nomancry/ and ncp-examples/ (copied to examples/):
#   docker build -f ../ncp-deploy/Dockerfile --build-arg APP_SRC=examples/production_service/server.nc -t nc-service:latest .

FROM rust:1.85-alpine AS builder

RUN apk add --no-cache musl-dev gcc

WORKDIR /src
COPY Cargo.toml Cargo.lock build.rs ./
COPY src ./src
COPY runtime ./runtime
COPY packages ./packages
COPY examples ./examples

ARG APP_SRC=examples/production_service/server.nc
ARG APP_NAME=app

# Build the Nomancry compiler (zero external Rust crate dependencies)
RUN cargo build --release --bin nc

# Compile the target Nomancry application into a single hardened static musl ELF binary
RUN ./target/release/nc build "${APP_SRC}" \
    --hardened \
    --os-sandbox-strict \
    --static \
    -o "/tmp/${APP_NAME}"
RUN strip "/tmp/${APP_NAME}" || true

FROM gcr.io/distroless/static-debian12:nonroot

ARG APP_NAME=app
COPY --from=builder "/tmp/${APP_NAME}" /usr/local/bin/app

ENV BIND_HOST=0.0.0.0
EXPOSE 8080
USER nonroot:nonroot
ENTRYPOINT ["/usr/local/bin/app"]
