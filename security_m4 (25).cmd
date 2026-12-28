@echo off
if not exist evidence mkdir evidence
docker compose exec -T db mkdir -p /opt/oracle/oradata/FREE/wallet
docker compose exec -T db sqlplus / as sysdba < m4\tde.sql > evidence\T11.txt
type evidence\T11.txt
docker ps --format "table {{.Names}}\t{{.Ports}}" > evidence\T13.txt
type evidence\T13.txt
