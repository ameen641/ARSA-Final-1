WHENEVER SQLERROR EXIT FAILURE
ALTER SESSION SET CONTAINER=FREEPDB1;
REVOKE EXEMPT ACCESS POLICY FROM system;
UPDATE ars_restore.students SET full_name='Student '||student_id, national_id=LPAD(900000000+student_id,10,'0'), phone=NULL, dob=DATE '2000-01-01';
UPDATE ars_restore.lecturers SET full_name='Lecturer '||lecturer_id;
UPDATE ars_restore.app_users SET password_hash='MASKED';
COMMIT;
