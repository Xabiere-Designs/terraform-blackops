.PHONY: help up down logs status clean

# Default target - show available commands
help:
	@echo "LocalStack Management Commands:"
	@echo "  make up      - Start LocalStack container"
	@echo "  make down    - Stop LocalStack container"
	@echo "  make logs    - Show LocalStack logs (follow)"
	@echo "  make status  - Check LocalStack container status"
	@echo "  make clean   - Stop and remove LocalStack volumes"

# Start LocalStack
up:
	@echo "Starting LocalStack..."
	docker compose -f localstack/docker-compose.yml up -d
	@echo "Waiting for LocalStack to be ready..."
	@sleep 5
	@curl -s http://localhost:4566/_localstack/health | grep -q running && echo "✓ LocalStack is ready!" || echo "⚠ LocalStack may still be initializing"

# Stop LocalStack
down:
	@echo "Stopping LocalStack..."
	docker compose -f localstack/docker-compose.yml down

# Show logs
logs:
	docker compose -f localstack/docker-compose.yml logs -f

# Check status
status:
	@docker compose -f localstack/docker-compose.yml ps
	@echo ""
	@curl -s http://localhost:4566/_localstack/health 2>/dev/null && echo "" || echo "LocalStack is not responding"

# Clean everything (stop + remove volumes)
clean:
	@echo "Cleaning up LocalStack..."
	docker compose -f localstack/docker-compose.yml down -v
	@echo "✓ LocalStack cleaned"
