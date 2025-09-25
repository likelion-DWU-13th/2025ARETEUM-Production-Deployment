include .env

.PHONY: up down restart logs ps reload-nginx build-frontend sync-frontend build-backend

up:
	docker compose up -d

down:
	docker compose down

restart:
	docker compose down && docker compose up -d

logs:
	docker compose logs -f --tail=200

ps:
	docker compose ps

reload-nginx:
	docker exec $(COMPOSE_PROJECT_NAME)-nginx nginx -s reload

# 프론트 빌드 (Node 미설치 서버에서도 동작)
build-frontend:
	cd ../festival-frontend && \
	docker run --rm -v $$PWD:/app -w /app node:20-alpine sh -lc "npm ci && npm run build"

sync-frontend:
	rm -rf ./frontend/* ; \
	mkdir -p ./frontend ; \
	cp -r ../festival-frontend/$(FRONTEND_BUILD_DIR)/* ./frontend/

build-backend:
	docker compose build backend