# --- Stage 1: Build Stage ---
# Using the latest Go 1.25 on Alpine for a small footprint builder
FROM golang:1.25-alpine AS builder

# Install build dependencies (git, certs, curl for Atlas)
RUN apk add --no-cache git ca-certificates curl && update-ca-certificates

# Install Atlas CLI for database migrations
RUN curl -sSf https://atlasgo.sh | sh

WORKDIR /src

# Leverage Docker cache for dependencies
COPY go.mod go.sum ./
RUN go mod download

# Copy the rest of the source code
COPY . .

# Build the binary
# -ldflags="-s -w" strips debug information to reduce size
# CGO_ENABLED=0 ensures a fully static binary (no libc dependency)
RUN CGO_ENABLED=0 GOOS=linux go build \
	-ldflags="-s -w" \
	-o /bin/app .

# --- Stage 2: Final Runtime Stage ---
# Using Alpine for minimal footprint while supporting health checks
FROM alpine:latest

# Install ca-certificates and wget for HTTPS and health checks
RUN apk --no-cache add ca-certificates wget

# Create a non-root user
RUN addgroup -g 65534 -S nonroot && adduser -u 65534 -S nonroot -G nonroot

# Copy our static binary
COPY --from=builder /bin/app /app

# Run as a non-privileged user for security
USER nonroot:nonroot

# Standard Go web port or your custom port
EXPOSE 8080

ENTRYPOINT ["/app"]