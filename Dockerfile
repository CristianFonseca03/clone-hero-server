FROM debian:bullseye-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl unzip libgssapi-krb5-2 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

RUN curl -fsSL "https://github.com/clonehero-game/releases/releases/download/V1.0.0.4080/CloneHero-standalone_server.zip" -o server.zip \
    && unzip server.zip "ChStandaloneServer-v1.0.0.4080-final/linux-x64/Server" -d /tmp \
    && mv /tmp/ChStandaloneServer-v1.0.0.4080-final/linux-x64/Server ./Server \
    && chmod +x ./Server \
    && rm server.zip \
    && apt-get purge -y --auto-remove curl unzip

COPY docker-entrypoint.sh /app/docker-entrypoint.sh
RUN chmod +x /app/docker-entrypoint.sh

ENV DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1

EXPOSE 14242/udp

ENTRYPOINT ["/app/docker-entrypoint.sh"]
