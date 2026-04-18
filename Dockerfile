FROM debian:bullseye-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl unzip libgssapi-krb5-2 \
    && curl -fsSL "https://github.com/clonehero-game/releases/releases/download/V1.0.0.4080/CloneHero-standalone_server.zip" -o /tmp/server.zip \
    && unzip /tmp/server.zip "ChStandaloneServer-v1.0.0.4080-final/linux-x64/Server" -d /tmp \
    && mkdir -p /app \
    && mv /tmp/ChStandaloneServer-v1.0.0.4080-final/linux-x64/Server /app/Server \
    && chmod +x /app/Server \
    && rm /tmp/server.zip \
    && apt-get purge -y --auto-remove curl unzip \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd -r clonehero \
    && useradd -r -g clonehero -u 1001 clonehero \
    && chown -R clonehero:clonehero /app

WORKDIR /app

COPY --chown=clonehero:clonehero docker-entrypoint.sh ./docker-entrypoint.sh
RUN chmod +x /app/docker-entrypoint.sh

ENV DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1

USER clonehero

EXPOSE 14242/udp

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD cat /proc/[0-9]*/comm 2>/dev/null | grep -qxF Server || exit 1

ENTRYPOINT ["/app/docker-entrypoint.sh"]
