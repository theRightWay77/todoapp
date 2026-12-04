include .env
export

export PROJECT_ROOT=$(shell pwd)

env-up:
	export POSTGRES_PASSWORD=admin
	docker compose up -d todoapp-postgres

env-down:
	docker compose down todoapp-postgres

env-cleanup:
	@read -p "Очистить все файлы окружения? Опасность утери данных. [y/N]: " ans; \
	if [ "$$ans" = "y" ]; then \
		docker compose down todoapp-postgres && \
		rm -rf out/pgdata && \
		echo "Фвйлы окружения очищены."; \
	else \
		echo "Очистка окружения отменена."; \
	fi

migrate-create:
	@if [ -z "$(seq)"]; then \
		echo "Отсуствует обязательный параметр seq. Пример: make migrate-create seq=init"; \
		exit 1; \
	fi; \
	docker compose run --rm todoapp-postgres-migrate \
	create \
	-ext sql \
	-dir /migrations \
	-seq "$(seq)"

migrate-up:
	@make migrate-action action=up

migrate-down:
	@make migrate-action action=down

migrate-action:
	@if [ -z "$(action)"]; then \
		echo "Отсуствует обязательный параметр action. Пример: make migrate-create action=down 1"; \
		exit 1; \
	fi; \
	docker compose run --rm todoapp-postgres-migrate \
	-path /migrations \
	-database postgres://${POSTGRES_USER}:${POSTGRES_PASSWORD}@todoapp-postgres:5432/${POSTGRES_DB}?sslmode=disable \
	"$(action)"

env-port-forward:
	@docker compose up -d port-forwarder

env-port-forward-close:
	@docker compose down port-forwarder


test-target:
	@echo "value: $(var)"


