#!/usr/bin/env bash
# Generates traffic, errors and security events: sudo bash scripts/test.sh
for i in $(seq 1 200); do
  curl -s localhost:8000/ >/dev/null
  (( i % 4 == 0 )) && curl -s localhost:8000/error >/dev/null
  sleep 1
done &
docker compose exec -u root app cat /etc/shadow >/dev/null
docker compose exec -u root app pip --version
sleep 5
echo "--- Falco events ---"
docker compose logs falco | grep '"priority"' | tail -5
wait
