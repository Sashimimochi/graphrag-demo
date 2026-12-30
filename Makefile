setup:
	mkdir -p data
	curl https://raw.githubusercontent.com/gusye1234/nano-graphrag/main/tests/mock_data.txt > ./data/dickens.txt
	@make up

launch:
	docker-compose up -d

launch-local:
	docker-compose --profile local up -d

open:
	open http://localhost:8501
	open http://localhost:9621

up:
	@make launch
	@make open

up-local:
	@make launch-local
	@make open

check-docling:
	docker compose exec app docling --version
	docker compose exec app python -c "from raganything import RAGAnything, RAGAnythingConfig; rag = RAGAnything(config=RAGAnythingConfig(parser='docling')); print('✅ Docling installed properly' if rag.check_parser_installation() else '❌ Docling installation issue')"

jupyter:
	docker-compose exec app jupyter lab --allow-root --no-browser --ip 0.0.0.0 --port 8888

server:
	open http://localhost:9621

down:
	docker-compose down --volumes
	docker system prune -f

down-local:
	docker-compose --profile local down --volumes
	docker system prune -f

# Set up the local Python environment from the committed lockfile.
sync-dependencies:
	uv sync --locked --no-dev

# Re-resolve dependencies after editing direct dependency pins in pyproject.toml.
lock-dependencies:
	uv lock

# Upgrade all eligible transitive dependencies, then review and commit uv.lock.
upgrade-dependencies:
	uv lock --upgrade

# Build and start
build-force:
	docker-compose build --no-cache
	@make up

clean:
	@make down
	rm -rf sample/ neo4j/*
	docker-compose down --rmi all --volumes --remove-orphans

clean-local:
	@make down-local
	rm -rf sample/ neo4j/*
	docker-compose --profile local down --rmi all --volumes --remove-orphans

allclean:
	@make clean
	rm lightrag.log
	rm -rf data/
	rm -rf visualize/
	rm -rf dickens/
	rm -rf lib/
	rm -rf neo4j/
