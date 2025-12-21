# GORM and Atlas Setup Guide

This project uses **GORM** as the ORM (Object-Relational Mapping) library and **Atlas** for database schema management and migrations.

## Table of Contents
- [GORM Setup](#gorm-setup)
- [Atlas Setup](#atlas-setup)
- [Usage Examples](#usage-examples)
- [Migration Workflow](#migration-workflow)
- [Best Practices](#best-practices)

---

## GORM Setup

### What is GORM?
GORM is a developer-friendly ORM library for Go that provides:
- Auto migrations
- Associations (has one, has many, belongs to, many to many)
- Hooks (before/after create/save/update/delete/find)
- Preloading (eager loading)
- Transactions
- SQL Builder
- Auto-created/updated timestamps

### Installation
GORM and its PostgreSQL driver are already installed:
```bash
go get -u gorm.io/gorm
go get -u gorm.io/driver/postgres
```

### Basic Usage

#### 1. Get a GORM Instance
```go
import "virtual-garden-server/internal/database"

// Get GORM instance
db := database.GetGorm()
```

#### 2. Define Models
Models are defined in `internal/models/`. Example:

```go
package models

import (
    "time"
    "gorm.io/gorm"
)

type User struct {
    ID           uint           `gorm:"primaryKey" json:"id"`
    Email        string         `gorm:"uniqueIndex;not null;size:255" json:"email"`
    Username     string         `gorm:"uniqueIndex;not null;size:100" json:"username"`
    PasswordHash string         `gorm:"not null;size:255" json:"-"`
    CreatedAt    time.Time      `gorm:"autoCreateTime" json:"created_at"`
    UpdatedAt    time.Time      `gorm:"autoUpdateTime" json:"updated_at"`
    DeletedAt    gorm.DeletedAt `gorm:"index" json:"deleted_at,omitempty"`
}
```

#### 3. CRUD Operations

**Create:**
```go
user := models.User{
    Email:        "user@example.com",
    Username:     "johndoe",
    PasswordHash: "hashed_password",
}
result := db.Create(&user)
if result.Error != nil {
    // Handle error
}
```

**Read:**
```go
var user models.User

// Find by primary key
db.First(&user, 1)

// Find by condition
db.Where("email = ?", "user@example.com").First(&user)

// Find all
var users []models.User
db.Find(&users)
```

**Update:**
```go
// Update single field
db.Model(&user).Update("Username", "newusername")

// Update multiple fields
db.Model(&user).Updates(models.User{Username: "newusername", Email: "new@example.com"})

// Update with map
db.Model(&user).Updates(map[string]interface{}{"Username": "newusername", "Email": "new@example.com"})
```

**Delete:**
```go
// Soft delete (sets DeletedAt)
db.Delete(&user, 1)

// Permanent delete
db.Unscoped().Delete(&user, 1)
```

---

## Atlas Setup

### What is Atlas?
Atlas is a modern database schema management tool that:
- Manages database schemas as code
- Generates migration files automatically
- Supports declarative and versioned migrations
- Provides schema diffing and validation
- Integrates with CI/CD pipelines

### Installation
Atlas CLI is installed in the Docker builder stage. For local development:

**macOS:**
```bash
brew install ariga/tap/atlas
```

**Linux:**
```bash
curl -sSf https://atlasgo.sh | sh
```

**Windows:**
```bash
curl https://release.ariga.io/atlas/atlas-windows-amd64-latest.exe -o atlas.exe
```

### Configuration
Atlas configuration is in `atlas.hcl`:

```hcl
env "docker" {
  src = "file://internal/database/schema"
  dev = "docker://postgres/17/dev?search_path=public"
  url = "postgres://${BLUEPRINT_DB_USERNAME}:${BLUEPRINT_DB_PASSWORD}@${BLUEPRINT_DB_HOST}:${BLUEPRINT_DB_PORT}/${BLUEPRINT_DB_DATABASE}?search_path=${BLUEPRINT_DB_SCHEMA}&sslmode=disable"
  
  migration {
    dir = "file://migrations"
  }
}
```

---

## Usage Examples

### Creating a New Model

1. **Define the model** in `internal/models/`:

```go
// internal/models/post.go
package models

import (
    "time"
    "gorm.io/gorm"
)

type Post struct {
    ID        uint           `gorm:"primaryKey" json:"id"`
    Title     string         `gorm:"not null;size:200" json:"title"`
    Content   string         `gorm:"type:text" json:"content"`
    UserID    uint           `gorm:"not null;index" json:"user_id"`
    User      User           `gorm:"foreignKey:UserID" json:"user"`
    CreatedAt time.Time      `gorm:"autoCreateTime" json:"created_at"`
    UpdatedAt time.Time      `gorm:"autoUpdateTime" json:"updated_at"`
    DeletedAt gorm.DeletedAt `gorm:"index" json:"deleted_at,omitempty"`
}

func (Post) TableName() string {
    return "posts"
}
```

2. **Update the schema** in `internal/database/schema/schema.sql`:

```sql
CREATE TABLE IF NOT EXISTS posts (
    id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    content TEXT,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX IF NOT EXISTS idx_posts_user_id ON posts(user_id);
CREATE INDEX IF NOT EXISTS idx_posts_deleted_at ON posts(deleted_at);
```

3. **Generate migration** (see Migration Workflow below)

---

## Migration Workflow

### 1. Update Schema
Edit `internal/database/schema/schema.sql` with your desired schema changes.

### 2. Generate Migration
```bash
# Using Atlas CLI locally
atlas migrate diff migration_name \
  --env docker \
  --to file://internal/database/schema

# Or using Docker
docker compose exec app atlas migrate diff migration_name \
  --env docker \
  --to file://internal/database/schema
```

### 3. Review Migration
Check the generated migration file in `migrations/` directory.

### 4. Apply Migration
```bash
# Using Atlas CLI
atlas migrate apply \
  --env docker \
  --url "postgres://user:pass@localhost:5432/dbname?sslmode=disable"

# Or using Docker
docker compose exec app atlas migrate apply --env docker
```

### 5. Verify Schema
```bash
atlas schema inspect \
  --env docker \
  --url "postgres://user:pass@localhost:5432/dbname?sslmode=disable"
```

---

## Best Practices

### GORM Best Practices

1. **Use Transactions for Multiple Operations:**
```go
db.Transaction(func(tx *gorm.DB) error {
    if err := tx.Create(&user).Error; err != nil {
        return err
    }
    if err := tx.Create(&profile).Error; err != nil {
        return err
    }
    return nil
})
```

2. **Use Preloading to Avoid N+1 Queries:**
```go
// Bad: N+1 queries
var users []models.User
db.Find(&users)
for _, user := range users {
    db.Model(&user).Association("Posts").Find(&user.Posts)
}

// Good: Single query with preload
var users []models.User
db.Preload("Posts").Find(&users)
```

3. **Use Scopes for Reusable Query Logic:**
```go
func ActiveUsers(db *gorm.DB) *gorm.DB {
    return db.Where("deleted_at IS NULL")
}

db.Scopes(ActiveUsers).Find(&users)
```

4. **Always Check Errors:**
```go
if result := db.Create(&user); result.Error != nil {
    log.Printf("Error creating user: %v", result.Error)
    return result.Error
}
```

### Atlas Best Practices

1. **Keep Schema Files Organized:**
   - One file per table or logical group
   - Use clear, descriptive names
   - Include comments for complex logic

2. **Review Migrations Before Applying:**
   - Always review generated migrations
   - Test in development first
   - Use `--dry-run` flag when available

3. **Version Control:**
   - Commit schema files and migrations
   - Never edit applied migrations
   - Use descriptive migration names

4. **Use Environments:**
   - Separate configs for dev, staging, prod
   - Use environment variables for credentials
   - Never hardcode sensitive data

---

## Troubleshooting

### GORM Connection Issues
```go
// Check if connection is alive
sqlDB, err := db.DB()
if err != nil {
    log.Fatal(err)
}
if err := sqlDB.Ping(); err != nil {
    log.Fatal("Database connection failed:", err)
}
```

### Atlas Migration Conflicts
```bash
# Check current migration status
atlas migrate status --env docker

# Validate schema
atlas schema inspect --env docker

# Rollback if needed (manual)
# Edit the database or create a new migration to revert changes
```

### Enable GORM Debug Mode
```go
db := database.GetGorm()
db = db.Debug() // Logs all SQL queries
```

---

## Additional Resources

- [GORM Documentation](https://gorm.io/docs/)
- [Atlas Documentation](https://atlasgo.io/docs)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)

---

## Quick Reference

### Common GORM Methods
- `Create()` - Insert records
- `First()`, `Last()`, `Find()` - Query records
- `Update()`, `Updates()` - Update records
- `Delete()` - Delete records (soft delete)
- `Unscoped()` - Query/delete including soft-deleted records
- `Where()` - Add conditions
- `Order()` - Sort results
- `Limit()`, `Offset()` - Pagination
- `Joins()` - SQL joins
- `Preload()` - Eager loading

### Common Atlas Commands
- `atlas migrate diff` - Generate migration
- `atlas migrate apply` - Apply migrations
- `atlas migrate status` - Check migration status
- `atlas schema inspect` - Inspect current schema
- `atlas schema apply` - Apply schema directly (declarative)
