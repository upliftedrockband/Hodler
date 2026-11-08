# Stage 1: Build Flutter web app
#
# The Flutter SDK is installed from the official release archive instead of a
# prebuilt image so the exact version used locally and in CI is reproducible
# (ghcr.io/cirruslabs/flutter lags behind patch releases).
FROM debian:bookworm-slim AS build

ARG FLUTTER_VERSION=3.44.7
ARG REOWN_PROJECT_ID=""
ARG REOWN_RELAY_URL=""

ENV FLUTTER_ROOT=/opt/flutter
ENV PATH="${FLUTTER_ROOT}/bin:${PATH}"

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      git \
      unzip \
      xz-utils \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL \
      "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
      | tar -xJ -C /opt \
    && git config --global --add safe.directory "${FLUTTER_ROOT}" \
    && flutter --version

WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .

RUN flutter build web --release --base-href "/" --pwa-strategy offline-first \
      --dart-define=REOWN_PROJECT_ID="${REOWN_PROJECT_ID}" \
      --dart-define=REOWN_RELAY_URL="${REOWN_RELAY_URL}"

# Stage 2: Serve with Nginx
FROM nginx:alpine

COPY --from=build /app/build/web /usr/share/nginx/html

# Support client-side routing (SPA fallback)
RUN echo 'server { \
    listen 80; \
    root /usr/share/nginx/html; \
    index index.html; \
    \
    types { \
      application/manifest+json  json; \
    } \
    \
    location / { \
        try_files $uri $uri/ /index.html; \
        add_header Cache-Control "no-cache" always; \
    } \
    \
    location = /index.html { \
        add_header Cache-Control "no-cache, no-store, must-revalidate" always; \
    } \
    \
    location = /flutter_service_worker.js { \
        add_header Cache-Control "no-cache" always; \
        add_header Service-Worker-Allowed "/" always; \
    } \
    \
    location /assets/ { \
        expires 1y; \
        add_header Cache-Control "public, immutable" always; \
    } \
    \
    location /icons/ { \
        expires 30d; \
        add_header Cache-Control "public" always; \
    } \
    \
    location /canvaskit/ { \
        expires 1y; \
        add_header Cache-Control "public, immutable" always; \
    } \
}' > /etc/nginx/conf.d/default.conf

COPY docker-entrypoint.sh /docker-entrypoint.sh
RUN chmod +x /docker-entrypoint.sh

EXPOSE 80

ENTRYPOINT ["/docker-entrypoint.sh"]
CMD ["nginx", "-g", "daemon off;"]
