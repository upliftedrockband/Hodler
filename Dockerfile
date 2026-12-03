# Combined Hodler image: the .NET API plus the Flutter web client embedded
# into wwwroot, so one container is a complete self-hosted instance.

# ---------------------------------------------------------------------------
# Flutter web client (Hodler.Mobile)
# ---------------------------------------------------------------------------
ARG FLUTTER_VERSION=3.44.7

FROM debian:bookworm-slim AS flutter-build

ARG FLUTTER_VERSION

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

WORKDIR /src/Hodler.Mobile

COPY Hodler.Mobile/pubspec.yaml Hodler.Mobile/pubspec.lock ./
RUN flutter pub get

COPY Hodler.Mobile/ ./
RUN flutter build web --release --base-href "/" --pwa-strategy offline-first

# ---------------------------------------------------------------------------
# .NET backend
# ---------------------------------------------------------------------------
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY Hodler.ApiService/Hodler.ApiService.csproj Hodler.ApiService/
RUN dotnet restore "Hodler.ApiService/Hodler.ApiService.csproj"
COPY . .
RUN dotnet publish "Hodler.ApiService/Hodler.ApiService.csproj" -c Release -o /app/publish

# ---------------------------------------------------------------------------
# Runtime
# ---------------------------------------------------------------------------
FROM mcr.microsoft.com/dotnet/aspnet:10.0

# "Development" for :dev tag, "Production" (default) for :latest
ARG ENVIRONMENT=Production

WORKDIR /app
COPY --from=build /app/publish .

# Copy Flutter web client into wwwroot so the .NET app serves the SPA
COPY --from=flutter-build /src/Hodler.Mobile/build/web/ ./wwwroot/
RUN test -f ./wwwroot/index.html || (echo "ERROR: Flutter web files missing from wwwroot!" && exit 1)

# Mark the UI as served by this Hodler instance. The Flutter client reads this
# marker and binds itself to the current origin instead of showing the server
# selection screen. The Aspire AppHost passes the API URL through a dart-define
# instead, so the dev build behaves the same way.
RUN sed -i 's|</head>|<meta name="hodler-embedded" content="true"></head>|' ./wwwroot/index.html \
    && grep -q 'name="hodler-embedded"' ./wwwroot/index.html

COPY entrypoint.sh .
RUN chmod +x /app/entrypoint.sh

ENV ASPNETCORE_ENVIRONMENT=${ENVIRONMENT} \
    DOTNET_ENVIRONMENT=${ENVIRONMENT} \
    ASPNETCORE_URLS="http://+:5469"

# Create a non-root user and group
RUN useradd --no-log-init --system --user-group --home-dir /app appuser
RUN chown -R appuser:appuser /app
USER appuser
ENTRYPOINT ["/app/entrypoint.sh"]
