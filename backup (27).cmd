@echo off
if not exist evidence mkdir evidence
docker compose exec -T db sqlplus -s / as sysdba < m4\before.sql
docker compose exec -T db expdp system/LocalSys123pw@//localhost/FREEPDB1 schemas=ARS_OWNER directory=DATA_PUMP_DIR dumpfile=ars.dmp logfile=exp.log reuse_dumpfiles=yes
docker compose exec -T db impdp system/LocalSys123pw@//localhost/FREEPDB1 directory=DATA_PUMP_DIR dumpfile=ars.dmp logfile=imp.log remap_schema=ARS_OWNER:ARS_RESTORE include=TABLE
docker compose exec -T db sqlplus -s / as sysdba < m4\mask.sql
docker compose exec -T db sqlplus -s / as sysdba < m4\verify.sql > evidence\T12.txt
type evidence\T12.txt
