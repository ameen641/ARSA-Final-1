ALTER SESSION SET CONTAINER=FREEPDB1;
SET PAGESIZE 100 LINESIZE 120
PROMPT === T12a row counts: original vs restored
SELECT 'app_users' name, (SELECT COUNT(*) FROM ars_owner.app_users) original, (SELECT COUNT(*) FROM ars_restore.app_users) restored FROM dual;
SELECT 'students' name, (SELECT COUNT(*) FROM ars_owner.students) original, (SELECT COUNT(*) FROM ars_restore.students) restored FROM dual;
SELECT 'lecturers' name, (SELECT COUNT(*) FROM ars_owner.lecturers) original, (SELECT COUNT(*) FROM ars_restore.lecturers) restored FROM dual;
SELECT 'courses' name, (SELECT COUNT(*) FROM ars_owner.courses) original, (SELECT COUNT(*) FROM ars_restore.courses) restored FROM dual;
SELECT 'course_offerings' name, (SELECT COUNT(*) FROM ars_owner.course_offerings) original, (SELECT COUNT(*) FROM ars_restore.course_offerings) restored FROM dual;
SELECT 'enrollments' name, (SELECT COUNT(*) FROM ars_owner.enrollments) original, (SELECT COUNT(*) FROM ars_restore.enrollments) restored FROM dual;
SELECT 'grade_audit' name, (SELECT COUNT(*) FROM ars_owner.grade_audit) original, (SELECT COUNT(*) FROM ars_restore.grade_audit) restored FROM dual;
PROMPT === T12b original vs masked
SELECT o.student_id, o.full_name, o.national_id, r.full_name masked_name, r.national_id masked_nid FROM ars_owner.students o JOIN ars_restore.students r ON r.student_id=o.student_id;
