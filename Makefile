.PHONY: up down logs test run clean
up:
	docker compose up --build -d
down:
	docker compose down
logs:
	docker compose logs -f app
test:
	mvn test
run:
	mvn spring-boot:run
clean:
	mvn clean
