package main

import (
	"log"
	"os" // 1. ADICIONADO: Necessário para ler variáveis de ambiente

	"github.com/avanti-dvp/ms-saudacoes-aleatorias/database"
	"github.com/avanti-dvp/ms-saudacoes-aleatorias/handlers"

	"github.com/gin-contrib/cors"
	"github.com/gin-gonic/gin"
)

func main() {
	database.ConnectDatabase()

	router := gin.Default()

	router.Use(cors.New(cors.Config{
		AllowOrigins:     []string{"*"},
		AllowMethods:     []string{"GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"},
		AllowHeaders:     []string{"Origin", "Content-Type", "Authorization"},
		ExposeHeaders:    []string{"Content-Length"},
		AllowCredentials: true,
	}))

	api := router.Group("/api")
	{
		api.POST("/saudacoes", handlers.CreateGreeting)
		api.GET("/saudacoes/aleatorio", handlers.GetRandomGreeting)
	}

	// 2. DINAMISMO: O Render injeta a porta na variável PORT
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080" // Fallback para rodar na sua máquina
	}

	log.Printf("Servidor subindo na porta %s...", port)

	// 3. CORREÇÃO: Usando a variável port em vez de fixar 8080
	if err := router.Run(":" + port); err != nil {
		log.Fatalf("failed to run server: %v", err)
	}
}