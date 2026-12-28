SET DEFINE OFF
SET SQLBLANKLINES ON
WHENEVER SQLERROR EXIT FAILURE
ALTER SESSION SET CONTAINER=FREEPDB1;
ALTER SESSION SET CURRENT_SCHEMA=ars_owner;
INSERT INTO app_users(user_id,username,password_hash,app_role) VALUES(1,'student1','$2a$10$cr.0LsvYMY3sm1Igp3ZR3eeH5goDxf9bauY1qFCZpyY6IT4a2BAUy','STUDENT');
INSERT INTO app_users(user_id,username,password_hash,app_role) VALUES(2,'student2','$2a$10$cr.0LsvYMY3sm1Igp3ZR3eeH5goDxf9bauY1qFCZpyY6IT4a2BAUy','STUDENT');
INSERT INTO app_users(user_id,username,password_hash,app_role) VALUES(3,'lecturer1','$2a$10$cr.0LsvYMY3sm1Igp3ZR3eeH5goDxf9bauY1qFCZpyY6IT4a2BAUy','LECTURER');
INSERT INTO app_users(user_id,username,password_hash,app_role) VALUES(4,'lecturer2','$2a$10$cr.0LsvYMY3sm1Igp3ZR3eeH5goDxf9bauY1qFCZpyY6IT4a2BAUy','LECTURER');
INSERT INTO app_users(user_id,username,password_hash,app_role) VALUES(5,'registrar1','$2a$10$cr.0LsvYMY3sm1Igp3ZR3eeH5goDxf9bauY1qFCZpyY6IT4a2BAUy','REGISTRAR');
INSERT INTO app_users(user_id,username,password_hash,app_role) VALUES(6,'registrar2','$2a$10$cr.0LsvYMY3sm1Igp3ZR3eeH5goDxf9bauY1qFCZpyY6IT4a2BAUy','REGISTRAR');
INSERT INTO app_users(user_id,username,password_hash,app_role) VALUES(7,'auditor1','$2a$10$cr.0LsvYMY3sm1Igp3ZR3eeH5goDxf9bauY1qFCZpyY6IT4a2BAUy','AUDITOR');
INSERT INTO students VALUES(1,1,'Test Student 1','0000000001',DATE '2004-01-01',NULL);
INSERT INTO lecturers VALUES(1,3,'Test Lecturer 1','CS');
INSERT INTO courses VALUES(1,'CS101','Course 1',3);
INSERT INTO course_offerings(offering_id,course_id,lecturer_id,term,section_no) VALUES(1,1,1,'2026-1',1);
INSERT INTO students VALUES(2,2,'Test Student 2','0000000002',DATE '2004-01-02',NULL);
INSERT INTO lecturers VALUES(2,4,'Test Lecturer 2','CS');
INSERT INTO courses VALUES(2,'CS102','Course 2',3);
INSERT INTO course_offerings(offering_id,course_id,lecturer_id,term,section_no) VALUES(2,2,2,'2026-1',1);
INSERT INTO enrollments(student_id,offering_id) VALUES(1,1);
INSERT INTO enrollments(student_id,offering_id) VALUES(2,1);
INSERT INTO enrollments(student_id,offering_id) VALUES(1,2);
INSERT INTO enrollments(student_id,offering_id) VALUES(2,2);
COMMIT;
