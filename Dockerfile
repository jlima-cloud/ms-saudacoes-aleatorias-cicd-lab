# Estágio de Build
FROM golang:1.21-alpine AS builder

# ESSENCIAL: Instala o compilador C para o SQLite
RUN apk add --no-cache git gcc musl-dev

WORKDIR /app

# Copia tudo (incluindo a pasta vendor que você subiu)
COPY . .

# CGO_ENABLED=1 é OBRIGATÓRIO para SQLite
# -mod=vendor usa os pacotes que você já enviou
RUN CGO_ENABLED=1 go build -mod=vendor -o main .

# Estágio Final
FROM alpine:latest
# Adiciona bibliotecas de execução necessárias
RUN apk add --no-cache ca-certificates libc6-compat
WORKDIR /root/
COPY --from=builder /app/main .

# Porta padrão (ajuste se seu código usar outra)
EXPOSE 8080

CMD ["./main"]