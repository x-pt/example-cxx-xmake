FROM debian:trixie-slim AS builder
LABEL author="X Author Name"

RUN apt-get update && \
    apt-get install -y --no-install-recommends build-essential ca-certificates curl git libreadline-dev tar unzip xz-utils && \
    rm -rf /var/lib/apt/lists/*
ARG XMAKE_VERSION=v3.1.3
RUN curl -fsSL "https://github.com/xmake-io/xmake/releases/download/${XMAKE_VERSION}/xmake-${XMAKE_VERSION}.gz.run" -o /tmp/xmake.run \
    && mkdir -p /tmp/xmake \
    && sh /tmp/xmake.run --noexec --quiet --target /tmp/xmake \
    && cd /tmp/xmake \
    && ./configure \
    && make --no-print-directory -j"$(nproc)" \
    && make --no-print-directory install PREFIX=/usr/local \
    && rm -rf /tmp/xmake /tmp/xmake.run

WORKDIR /app

# Copy source code
COPY . .

# Build the project
RUN xmake --root -y

# Runtime stage (glibc + libstdc++ compatible with debian:trixie)
FROM gcr.io/distroless/cc-debian13:nonroot

COPY --from=builder /app/build/bin/example-cxx-xmake /example-cxx-xmake

USER nonroot:nonroot

CMD ["/example-cxx-xmake"]
