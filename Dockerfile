FROM golang:1.21-alpine AS builder

# Instala ferramentas de compilação C para o SQLite
RUN apk add --no-cache git gcc musl-dev

WORKDIR /app
COPY . .

# UM ÚNICO comando de build, limpo e direto
RUN CGO_ENABLED=1 GOOS=linux go build -mod=vendor -a -installsuffix cgo -o main .

FROM alpine:latest
RUN apk --no-cache add ca-certificates libc6-compat

WORKDIR /root/
COPY --from=builder /app/main .
COPY --from=builder /app/.envrc . 

EXPOSE 8080
CMD ["./main"]