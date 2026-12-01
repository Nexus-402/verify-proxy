# verify-proxy as a container: a static binary on distroless, non-root.
#
#   docker build -t verify-proxy .
#   docker run -p 8080:8080 -e UPSTREAM_URL=http://my-mcp:3000/mcp \
#     -e NEXUS_REGISTERED_HOST=... -e NEXUS_CREATOR_KEY=... -e NEXUS_PUBLIC_KEY=... \
#     verify-proxy
#
# For a stdio server, build your own image FROM your server's and copy the
# binary in (see README.md): a stdio server must run beside the proxy.
#
# Both base images are pinned by digest: the tag names the release, the digest
# names the bytes. To upgrade, change the tag and the digest together:
#   docker buildx imagetools inspect golang:<tag>   (the first Digest line)
FROM golang:1.26.11-alpine@sha256:ecb67f987aa1a57794c91d19ade7ae0209f2f0f5496aaef9e6ae85ddf92d02ab AS build
WORKDIR /src
COPY go.mod ./
COPY *.go ./
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /verify-proxy .

FROM gcr.io/distroless/static-debian12:nonroot@sha256:afa5c872c891853ca7fcf1f12c3edb23f7eeef36189728842dd51042ff57f7ab
COPY --from=build /verify-proxy /verify-proxy
EXPOSE 8080
USER nonroot:nonroot
ENTRYPOINT ["/verify-proxy"]
