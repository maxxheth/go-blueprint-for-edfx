env "local" {
  src = "file://internal/database/schema"
  dev = "docker://postgres/17/dev?search_path=public"
  url = env("DATABASE_URL")
  
  migration {
    dir = "file://migrations"
  }
  
  format {
    migrate {
      diff = "{{ sql . \"  \" }}"
    }
  }
}

env "docker" {
  src = "file://internal/database/schema"
  dev = "docker://postgres/17/dev?search_path=public"
  
  # This will be constructed from environment variables
  url = "postgres://${BLUEPRINT_DB_USERNAME}:${BLUEPRINT_DB_PASSWORD}@${BLUEPRINT_DB_HOST}:${BLUEPRINT_DB_PORT}/${BLUEPRINT_DB_DATABASE}?search_path=${BLUEPRINT_DB_SCHEMA}&sslmode=disable"
  
  migration {
    dir = "file://migrations"
  }
  
  format {
    migrate {
      diff = "{{ sql . \"  \" }}"
    }
  }
}
