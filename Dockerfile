# Stage 1: Build Flutter web app
FROM ghcr.io/cirruslabs/flutter:3.35.7 AS build

WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .

ARG API_URL=http://localhost:5469
RUN sed -i "s|http://localhost:5469|${API_URL}|g" lib/environment.dart

RUN flutter build web --release --base-href "/"

# Stage 2: Serve with Nginx
FROM nginx:alpine

COPY --from=build /app/build/web /usr/share/nginx/html

# Support client-side routing (SPA fallback)
RUN echo 'server { \
    listen 80; \
    root /usr/share/nginx/html; \
    index index.html; \
    location / { \
        try_files $uri $uri/ /index.html; \
    } \
}' > /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]

