# Pull pre-built Flutter web client using an explicitly pinned image reference
ARG HODLER_UI_IMAGE=ghcr.io/assemnabill/hodler-app:dev

FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY Hodler.ApiService/Hodler.ApiService.csproj Hodler.ApiService/
RUN dotnet restore "Hodler.ApiService/Hodler.ApiService.csproj"
COPY . .
RUN dotnet publish "Hodler.ApiService/Hodler.ApiService.csproj" -c Release -o /app/publish

FROM ${HODLER_UI_IMAGE} AS flutter

FROM mcr.microsoft.com/dotnet/aspnet:10.0

# "Development" for :dev tag, "Production" (default) for :latest
ARG ENVIRONMENT=Production

WORKDIR /app
COPY --from=build /app/publish .

# Copy Flutter web client into wwwroot so the .NET app serves the SPA
COPY --from=flutter /usr/share/nginx/html/ ./wwwroot/
RUN test -f ./wwwroot/index.html || (echo "ERROR: Flutter web files missing from wwwroot!" && exit 1)

# Mark the UI as served by this Hodler instance. The Flutter client reads this
# marker and binds itself to the current origin instead of showing the server
# selection screen. The standalone hodler-app image does not set it.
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
