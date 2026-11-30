# Build stage: Hugo binary pinned to a fixed version
FROM alpine:3.22 AS build
ARG HUGO_VERSION=0.170.1
ARG TARGETARCH=amd64
RUN apk add --no-cache curl tar \
 && curl -fsSL "https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/hugo_${HUGO_VERSION}_linux-${TARGETARCH}.tar.gz" \
  | tar -xz -C /usr/local/bin hugo
WORKDIR /src
COPY . .
ENV HUGO_ENV=production
RUN hugo --gc --minify

# Runtime stage: serve one language (SITE_LANG = en | de) with nginx
FROM nginx:alpine
ARG SITE_LANG=en
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/public/${SITE_LANG} /usr/share/nginx/html
EXPOSE 80
