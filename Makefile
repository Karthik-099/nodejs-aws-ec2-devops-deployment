.PHONY: help install test lint docker-build docker-run setup-infra deploy-dev deploy-staging deploy-prod destroy clean

help:
	@echo "Available commands:"
	@echo "  make install          - Install dependencies"
	@echo "  make test            - Run tests"
	@echo "  make lint            - Run linter"
	@echo "  make docker-build    - Build Docker image"
	@echo "  make docker-run      - Run Docker container"
	@echo "  make setup-infra     - Setup AWS infrastructure"
	@echo "  make deploy-dev      - Deploy to dev environment"
	@echo "  make deploy-staging  - Deploy to staging environment"
	@echo "  make deploy-prod     - Deploy to production environment"
	@echo "  make destroy         - Destroy infrastructure"
	@echo "  make clean           - Clean build artifacts"

install:
	npm install

test:
	npm test

lint:
	npm run lint

docker-build:
	docker build -t nodejs-devops-app .

docker-run:
	docker-compose up -d

docker-stop:
	docker-compose down

setup-infra:
	chmod +x scripts/setup-infrastructure.sh
	./scripts/setup-infrastructure.sh

deploy-dev:
	chmod +x scripts/deploy.sh
	./scripts/deploy.sh dev

deploy-staging:
	chmod +x scripts/deploy.sh
	./scripts/deploy.sh staging

deploy-prod:
	chmod +x scripts/deploy.sh
	./scripts/deploy.sh production

destroy:
	chmod +x scripts/destroy.sh
	./scripts/destroy.sh $(ENV)

clean:
	rm -rf node_modules coverage dist build
	docker-compose down -v
