# 1. Estágio de Build
FROM golang:1.21-alpine AS builder

# Instala ferramentas de compilação C para o SQLite (GORM)
RUN apk add --no-cache git gcc musl-dev

WORKDIR /app

# Copia tudo (incluindo go.mod, go.sum e a pasta vendor)
COPY . .

# Build ÚNICO e CORRETO:
# CGO_ENABLED=1: Necessário para o driver de SQLite
# -mod=vendor: Usa as dependências que você já subiu, evitando erros de rede
RUN CGO_ENABLED=1 GOOS=linux go build -mod=vendor -a -installsuffix cgo -o main .

# 2. Estágio Final (Imagem Leve e Segura)
FROM alpine:latest
RUN apk --no-cache add ca-certificates libc6-compat

WORKDIR /root/

# Copia apenas o binário final
COPY --from=builder /app/main .

# Opcional: Se você usa variáveis de ambiente no .envrc para o banco
# Mas o Render prefere que você use as "Environment Variables" no Dashboard deles.
COPY --from=builder /app/.envrc . 

EXPOSE 8080

CMD ["./main"]