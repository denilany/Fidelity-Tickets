package atest

import (
	"context"
	"database/sql"
	"fmt"
	"os"
	"testing"
	"time"

	db "github.com/denilany/Fidelity-Tickets/db/sqlc"
	_ "github.com/lib/pq"
)

// newQueries uses the project's configured PostgreSQL database and rolls back
// every test transaction so tests don't leave changes behind.
func newQueries(t *testing.T) *db.Queries {
	t.Helper()
	dsn := os.Getenv("DATABASE_URL")
	fmt.Println("database url: ", dsn)
	if dsn == "" {
		t.Fatal("DATABASE_URL must point to the project's PostgreSQL database")
	}

	conn, err := sql.Open("postgres", dsn)
	if err != nil {
		t.Fatalf("open PostgreSQL connection: %v", err)
	}
	t.Cleanup(func() { _ = conn.Close() })

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	if err := conn.PingContext(ctx); err != nil {
		t.Fatalf("connect to PostgreSQL: %v", err)
	}

	tx, err := conn.BeginTx(context.Background(), nil)
	if err != nil {
		t.Fatalf("begin test transaction: %v", err)
	}
	t.Cleanup(func() { _ = tx.Rollback() })
	return db.New(tx)
}
