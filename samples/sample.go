// Go Sample - Various syntax highlighting elements
package main

import (
	"context"
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"time"
)

// Constants
const (
	ServerPort = ":8080"
	APIVersion = "v1"
	MaxRetries = 3
)

// Type definitions
type Status string

const (
	StatusPending   Status = "pending"
	StatusActive    Status = "active"
	StatusCompleted Status = "completed"
)

// Struct with tags
type User struct {
	ID        int       `json:"id"`
	Name      string    `json:"name"`
	Email     string    `json:"email,omitempty"`
	IsActive  bool      `json:"is_active"`
	CreatedAt time.Time `json:"created_at"`
	Status    Status    `json:"status"`
}

// Interface
type UserService interface {
	GetUser(id int) (*User, error)
	CreateUser(user *User) error
	UpdateUser(id int, user *User) error
	DeleteUser(id int) error
}

// Method receiver
func (u *User) Validate() error {
	if u.Name == "" {
		return fmt.Errorf("name is required")
	}
	if len(u.Name) > 100 {
		return fmt.Errorf("name must be less than 100 characters")
	}
	return nil
}

// Function with multiple returns
func fetchUser(id int) (*User, error) {

	// Simulate database query
	if id <= 0 {
		return nil, fmt.Errorf("invalid user ID: %d", id)
	}

	user := &User{
		ID:        id,
		Name:      fmt.Sprintf("User %d", id),
		Email:     "user@example.com",
		IsActive:  true,
		CreatedAt: time.Now(),
		Status:    StatusActive,
	}

	return user, nil
}

// HTTP handler
func handleUser(w http.ResponseWriter, r *http.Request) {
	// Switch statement
	switch r.Method {
	case http.MethodGet:
		user, err := fetchUser(1)
		if err != nil {
			http.Error(w, err.Error(), http.StatusBadRequest)
			return
		}

		// JSON encoding
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(user)

	case http.MethodPost:
		var user User
		if err := json.NewDecoder(r.Body).Decode(&user); err != nil {
			http.Error(w, "Invalid request body", http.StatusBadRequest)
			return
		}

		// Validate user
		if err := user.Validate(); err != nil {
			http.Error(w, err.Error(), http.StatusBadRequest)
			return
		}

		w.WriteHeader(http.StatusCreated)

	default:
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
	}
}

// Generic function (Go 1.18+)
func Contains[T comparable](slice []T, item T) bool {
	for _, v := range slice {
		if v == item {
			return true
		}
	}
	return false
}

// Goroutine and channel example
func worker(id int, jobs <-chan int, results chan<- int) {
	for job := range jobs {
		fmt.Printf("Worker %d processing job %d\n", id, job)
		time.Sleep(time.Second)
		results <- job * 2
	}
}

// Main function
func main() {
	// Map declaration
	config := map[string]interface{}{
		"host":    "localhost",
		"port":    8080,
		"debug":   true,
		"timeout": 30 * time.Second,
	}

	// Slice operations
	numbers := []int{1, 2, 3, 4, 5}
	doubled := make([]int, 0, len(numbers))

	// For loop
	for i, num := range numbers {
		doubled = append(doubled, num*2)
		fmt.Printf("Index: %d, Value: %d\n", i, num)
	}

	// Defer statement
	defer fmt.Println("Cleanup completed")

	// Error handling
	if err := startServer(); err != nil {
		log.Fatalf("Server failed: %v", err)
	}
}

// Helper function
func startServer() error {
	http.HandleFunc("/api/user", handleUser)

	fmt.Printf("Server starting on %s\n", ServerPort)
	return http.ListenAndServe(ServerPort, nil)
}
