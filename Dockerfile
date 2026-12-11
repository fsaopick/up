FROM alpine:3.20

ARG PB_VERSION=0.40.6
RUN apk add --no-cache ca-certificates curl unzip \
  && curl -fsSL "https://github.com/pocketbase/pocketbase/releases/download/v${PB_VERSION}/pocketbase_${PB_VERSION}_linux_amd64.zip" -o /tmp/pocketbase.zip \
  && unzip /tmp/pocketbase.zip -d /pb \
  && chmod +x /pb/pocketbase \
  && rm -f /tmp/pocketbase.zip

COPY pb_migrations /app/pb_migrations
COPY pb_hooks /app/pb_hooks

EXPOSE 8080
CMD ["sh", "-c", "/pb/pocketbase serve --http=0.0.0.0:${PORT:-8080} --dir=/pb/pb_data --migrationsDir=/app/pb_migrations --hooksDir=/app/pb_hooks --origins=https://fsaopick.github.io"]
