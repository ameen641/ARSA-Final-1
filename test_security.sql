SET SERVEROUTPUT ON
ALTER SESSION SET CONTAINER=FREEPDB1;
GRANT CREATE SESSION TO ars_owner;
CONNECT ars_owner/Owner123pw@//localhost/FREEPDB1
PROMPT === VPD without user: expect 0
SELECT COUNT(*) FROM enrollments;
PROMPT === VPD as student1: expect only student_id 1
EXEC ars_ctx_pkg.set_user(1)
SELECT enrollment_id, student_id, grade FROM enrollments;
CONNECT app_user/App123pw@//localhost/FREEPDB1
PROMPT === T3: direct table access, expect ORA- error
SELECT * FROM ars_owner.students;
PROMPT === T10: registrar reads national id
VARIABLE v VARCHAR2(10)
EXEC ars_owner.read_national_id(5,1,:v)
CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER=FREEPDB1;
REVOKE CREATE SESSION FROM ars_owner;
PROMPT === FGA evidence
SELECT dbusername, object_name, fga_policy_name, event_timestamp FROM unified_audit_trail WHERE fga_policy_name='FGA_NID';
