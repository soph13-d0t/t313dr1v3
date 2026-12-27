FROM oven/bun:1-alpine AS ui-build
ARG VERSION=dev
WORKDIR /src
COPY openapi ./openapi
COPY ui/package.json ui/bun.lock ./ui/
RUN bun install --frozen-lockfile --cwd ui
COPY ui ./ui
RUN VERSION="${VERSION}" bun run --cwd ui build

FROM golang:1.26-alpine AS build
WORKDIR /src
ARG VERSION=dev
ARG COMMIT=unknown
ARG BUILD_DATE=unknown
RUN apk add --no-cache ca-certificates git
COPY go.mod go.sum ./
RUN go mod download
COPY . .
COPY --from=ui-build /src/ui/dist ./ui/dist
RUN mkdir -p /out/cache/images
RUN CGO_ENABLED=0 go build -trimpath \
    -ldflags "-s -w -X main.version=${VERSION} -X main.commit=${COMMIT} -X main.date=${BUILD_DATE}" \
    -o /out/t313dr1v3 ./cmd/t313dr1v3

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build --chown=65532:65532 /out/cache/ /var/cache/t313dr1v3/
ENV T313DR1V3_CACHE_IMAGES_DIRECTORY=/var/cache/t313dr1v3/images
COPY --from=build /out/t313dr1v3 /usr/bin/t313dr1v3
EXPOSE 8080
USER nonroot:nonroot
ENTRYPOINT ["/usr/bin/t313dr1v3"]
CMD ["serve"]
