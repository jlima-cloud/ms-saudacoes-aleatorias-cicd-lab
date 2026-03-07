# Stage 1: Build
FROM golang:1.21-alpine AS builder
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o main .

# Stage 2: Final Image (Security Best Practice)
FROM alpine:latest
RUN apk --no-cache add ca-certificates
WORKDIR /root/
COPY --from=builder /app/main .
# Copia o .envrc se a aplicação precisar dele em runtime
COPY --from=builder /app/.envrc . 
EXPOSE 8080
CMD ["./main"]