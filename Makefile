build:
	docker compose up --build -d --remove-orphans
build-windows:
	powershell -Command "$$env:PWD = (Get-Location).Path; docker compose up --build -d --remove-orphans"
up:
	docker compose up -d

up-windows:
	powershell -Command "$$env:PWD = (Get-Location).Path; docker compose up -d"

up-v
  docker compose up 

down:
	docker compose down

down-v:
	docker compose down -v

status:
  docker ps -a

show-logs:
 docker compose logs

server-logs:
	docker compose logs api

restart:
  docker compose restart

prune:
  docker system prune

remove-images:
  @read -p "WARNING: This will remove all Docker  images. Are you sure want to continue? (y/N) " confirm; \
  if [ "$$confirm" = "y" ] || [ "$$confirm" = "Y" ]; then \
    docker rmi -f $$(docker images -q); \
  else \
    echo "Operation canceled."; \
  fi

remove-volumes:
  @read -p "WARNING: This will remove all Docker volumes. Are you sure want to continue? (y/N) " confirm; \
  if [ "$$confirm" = "y" ] || [ "$$confirm" = "Y" ]; then \
    docker volume rm -f $$(docker volume ls -q); \
  else \
    echo "Operation canceled."; \
  fi

stop-container:
  @read -p "WARNING: This will stop all running Docker containers. Are you sure want to continue? (y/N) " confirm; \
  if [ "$$confirm" = "y" ] || [ "$$confirm" = "Y" ]; then \
    docker stop $$(docker ps -q); \
  else \
    echo "Operation canceled."; \
  fi
remove-container:
   @read -p "Enter the container ID to remove: " container_id; \
   if [ -n "$$container_id" ]; then \
     docker rm -f "$$container_id"
   else \
     echo "No container ID provided."; \
   fi


format:
	find . -name '*.py' -not -path './fastapi_service/src/alembic/*' -not -path './env/*' -exec isort {} \; && \
	find . -name '*.py' -not -path './fastapi_service/src/alembic/*' -not -path './env/*' -exec black {} \;

lint:
   find . -type f -name '*.py' -print0 | xargs -0 pylint --disable=R,C || true 

test:
    python -m pytest -vv --cov=tests

migrate-init:
    docker compose exec api alembic init alembic

migrate-up:
    docker compose exec api alembic upgrade head

migrate-new:
    docker compose exec api alembic revision --autogenerate -m "New migration"

#Airflow commands
airflow-init:
    docker compose up airflow-init

airflow-migrate:
    docker compose  exec airflow-apiserver airflow db migrate

airflow-reset-migrate:
    docker compose exec airflow-apiserver airflow db reset --yes && docker compose exec airflow-apiserver airflow db migrate

airflow-up:
    docker compose up -d airflow-apiserver airflow-scheduler airflow-dag-processor

airflow-logs:
	docker compose logs airflow-apiserver airflow-scheduler airflow-dag-processor

airflow-restart:
  docker compose restart airflow-apiserver airflow-scheduler airflow-dag-processor

#Database commands
db-connect:
	docker compose exec postgres-db psql -U postgres -d postgres_database

ml-training-db-connect:
	docker compose exec ml-training-db psql -U postgres -d postgres_ml_training_database

# Main server

main-up:

