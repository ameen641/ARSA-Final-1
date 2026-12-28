# Secure University Academic Records System
Requires Docker Desktop. Run inside `project/` (local lab passwords only).

1. `docker compose up -d --build` and wait for DATABASE IS READY TO USE (db scripts 01-04 run automatically).
2. Open http://localhost:3000 . Users: student1, student2, lecturer1, lecturer2, registrar1, registrar2, auditor1 ; password Pass123!
3. Security tests: `docker compose exec -T db sqlplus -s / as sysdba < tests\test_security.sql`
4. Lab: `docker compose exec -T db sqlplus -s / as sysdba < lab\lab.sql` then `docker compose -f docker-compose.yml -f lab/compose.yml up -d --build lab` (http://localhost:8090)
5. Backup, restore, masking: `m4\backup.cmd` ; encryption and ports (once): `m4\security_m4.cmd`

A rebuild from empty with this final folder has not been tested.
