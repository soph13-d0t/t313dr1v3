FROM alpine:3.23 AS cache
RUN mkdir -p /cache/images

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=cache --chown=65532:65532 /cache/ /var/cache/t313dr1v3/
ENV T313DR1V3_CACHE_IMAGES_DIRECTORY=/var/cache/t313dr1v3/images
ARG TARGETPLATFORM
COPY $TARGETPLATFORM/t313dr1v3 /usr/bin/t313dr1v3
EXPOSE 8080
ENTRYPOINT ["/usr/bin/t313dr1v3"]
CMD ["serve"]
