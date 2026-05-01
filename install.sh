cp BAK/her_plat/configure her_plat/configure
chmod +x scripts/build-heritage.sh
chmod +x scripts/entrypoint.sh
docker compose --f ./docker-compose.yml --project-directory . up -d
