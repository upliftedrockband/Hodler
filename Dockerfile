# Combined Hodler image: the .NET API plus the Flutter web client embedded
# into wwwroot, so one container is a complete self-hosted instance.

# ---------------------------------------------------------------------------
# Flutter web client (Hodler.Mobile)
# ---------------------------------------------------------------------------
ARG FLUTTER_VERSION=3.44.7

# The web build is plain JS/Wasm, identical for every target, so it always runs
# natively on the build machine instead of under arm64 emulation.
FROM --platform=$BUILDPLATFORM debian:bookworm-slim AS flutter-build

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
# --no-wasm-dry-run: since Flutter 3.29 a JavaScript release build also compiles the
# whole app with dart2wasm only to check it would compile. That dry run doubles the
# build's peak memory (2.3 GB -> 1.2 GB without it) and adds time without changing
# the JavaScript output. Keep it off so small builders can compile the client.
# --no-web-resources-cdn embeds the web resources so the UI makes no gstatic/CDN requests.
RUN flutter build web --release --base-href "/" --pwa-strategy offline-first --no-wasm-dry-run --no-web-resources-cdn

FROM scratch AS web
COPY --from=flutter-build /src/Hodler.Mobile/build/web/ /web/

# ---------------------------------------------------------------------------
# .NET backend
# ---------------------------------------------------------------------------
# The SDK also runs natively and cross-publishes for the requested target
# architecture (amd64 -> x64, arm64 -> arm64), which is much faster than QEMU.
FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:10.0 AS build
ARG TARGETARCH
# Wait for the web client before compiling .NET. BuildKit would otherwise run
# dart2js (~2 GB) and the .NET build side by side, and builders with about 2 GB
# of memory (Zenith) kill dart2js. Sequential stages cost a minute of CI time.
COPY --from=web /web/index.html /tmp/web-client-built
WORKDIR /src
COPY Hodler.ApiService/Hodler.ApiService.csproj Hodler.ApiService/
RUN dotnet restore "Hodler.ApiService/Hodler.ApiService.csproj" -a "$TARGETARCH"
COPY . .
RUN dotnet publish "Hodler.ApiService/Hodler.ApiService.csproj" -c Release -a "$TARGETARCH" \
      --self-contained false -o /app/publish

# ---------------------------------------------------------------------------
# Runtime
# ---------------------------------------------------------------------------
FROM mcr.microsoft.com/dotnet/aspnet:10.0

# "Development" for :dev tag, "Production" (default) for :latest
ARG ENVIRONMENT=Production

WORKDIR /app
COPY --from=build /app/publish .

# Copy Flutter web client into wwwroot so the .NET app serves the SPA
COPY --from=web /web/ ./wwwroot/
RUN test -f ./wwwroot/index.html || (echo "ERROR: Flutter web files missing from wwwroot!" && exit 1)

# Mark the UI as served by this Hodler instance. The Flutter client reads this
# marker and binds itself to the current origin instead of showing the server
# selection screen. The Aspire AppHost passes the API URL through a dart-define
# instead, so the dev build behaves the same way.
RUN grep -q 'name="hodler-embedded"' ./wwwroot/index.html \
    || sed -i 's|</head>|<meta name="hodler-embedded" content="true"></head>|' ./wwwroot/index.html \
    && grep -q 'name="hodler-embedded"' ./wwwroot/index.html

ENV ASPNETCORE_ENVIRONMENT=${ENVIRONMENT} \
    DOTNET_ENVIRONMENT=${ENVIRONMENT}

# Create a non-root user and group. /data is the optional state directory
# (HODLER_SECRETS_DIR=/data/secrets); a named volume mounted there inherits this
# ownership, so the app can keep its generated keys without running as root.
RUN useradd --no-log-init --system --user-group --home-dir /app appuser \
    && mkdir -p /data \
    && chown -R appuser:appuser /app /data
USER appuser

# ASP.NET's default HTTP port; managed platforms may override it with PORT.
EXPOSE 8080

# The image has no curl; the app probes its own /health and exits 0/1.
HEALTHCHECK --interval=30s --timeout=10s --start-period=90s --retries=3 \
    CMD ["dotnet", "/app/Hodler.ApiService.dll", "--healthcheck"]

ENTRYPOINT ["dotnet", "Hodler.ApiService.dll"]
