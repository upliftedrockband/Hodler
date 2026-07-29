# Stage 1: Build Flutter web app
FROM ghcr.io/cirruslabs/flutter:3.35.7 AS build

WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .

RUN flutter build web --release --base-href "/" --pwa-strategy offline-first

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
