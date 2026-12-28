SET DEFINE OFF
SET SQLBLANKLINES ON
WHENEVER SQLERROR EXIT FAILURE
ALTER SESSION SET CONTAINER=FREEPDB1;
ALTER SESSION SET CURRENT_SCHEMA=ars_owner;
CREATE PACKAGE ars_api AS
  PROCEDURE get_login(p_name VARCHAR2, c OUT SYS_REFCURSOR);
  PROCEDURE login_result(p_name VARCHAR2, p_ok NUMBER);
  PROCEDURE my_grades(p_user NUMBER, c OUT SYS_REFCURSOR);
  PROCEDURE my_roster(p_user NUMBER, c OUT SYS_REFCURSOR);
  PROCEDURE set_grade(p_user NUMBER, p_enr NUMBER, p_grade NUMBER);
  PROCEDURE submit_section(p_user NUMBER, p_off NUMBER);
  PROCEDURE publish_section(p_user NUMBER, p_off NUMBER);
  PROCEDURE request_change(p_user NUMBER, p_enr NUMBER, p_grade NUMBER, p_reason VARCHAR2);
  PROCEDURE approve_change(p_user NUMBER, p_req NUMBER);
  PROCEDURE audit_log(p_user NUMBER, c OUT SYS_REFCURSOR);
END;
/
CREATE PACKAGE BODY ars_api AS
  PROCEDURE need(p_user NUMBER, p_role VARCHAR2) IS n NUMBER;
  BEGIN
    SELECT COUNT(*) INTO n FROM app_users WHERE user_id=p_user AND app_role=p_role AND active=1;
    IF n=0 THEN raise_application_error(-20001,'Access denied'); END IF;
  END;
  PROCEDURE one_row IS
  BEGIN
    IF SQL%ROWCOUNT=0 THEN raise_application_error(-20001,'Access denied'); END IF;
  END;
  PROCEDURE get_login(p_name VARCHAR2, c OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN c FOR SELECT user_id,password_hash,app_role FROM app_users
      WHERE username=p_name AND active=1 AND (locked_until IS NULL OR locked_until<SYSTIMESTAMP);
  END;
  PROCEDURE login_result(p_name VARCHAR2, p_ok NUMBER) IS
  BEGIN
    IF p_ok=1 THEN
      UPDATE app_users SET failed_attempts=0, locked_until=NULL WHERE username=p_name;
    ELSE
      UPDATE app_users SET
        locked_until=CASE WHEN failed_attempts>=4 THEN SYSTIMESTAMP+INTERVAL '15' MINUTE ELSE locked_until END,
        failed_attempts=CASE WHEN failed_attempts>=4 THEN 0 ELSE failed_attempts+1 END
      WHERE username=p_name;
      INSERT INTO security_events(actor,event_type,outcome) VALUES(SUBSTR(p_name,1,50),'LOGIN','FAIL');
    END IF;
    COMMIT;
  END;
  PROCEDURE my_grades(p_user NUMBER, c OUT SYS_REFCURSOR) IS
  BEGIN
    need(p_user,'STUDENT');
    OPEN c FOR SELECT k.code,k.title,CASE WHEN o.status='PUBLISHED' THEN e.grade END grade
      FROM students s JOIN enrollments e USING(student_id) JOIN course_offerings o USING(offering_id)
      JOIN courses k USING(course_id) WHERE s.user_id=p_user;
  END;
  PROCEDURE my_roster(p_user NUMBER, c OUT SYS_REFCURSOR) IS
  BEGIN
    need(p_user,'LECTURER');
    OPEN c FOR SELECT offering_id,o.status,e.enrollment_id,s.full_name,e.grade
      FROM lecturers l JOIN course_offerings o USING(lecturer_id) JOIN enrollments e USING(offering_id)
      JOIN students s USING(student_id) WHERE l.user_id=p_user;
  END;
  PROCEDURE set_grade(p_user NUMBER, p_enr NUMBER, p_grade NUMBER) IS v_old NUMBER;
  BEGIN
    need(p_user,'LECTURER');
    SELECT e.grade INTO v_old FROM enrollments e
      JOIN course_offerings o ON o.offering_id=e.offering_id
      JOIN lecturers l ON l.lecturer_id=o.lecturer_id
      WHERE e.enrollment_id=p_enr AND l.user_id=p_user AND o.status='OPEN' FOR UPDATE;
    UPDATE enrollments SET grade=p_grade WHERE enrollment_id=p_enr;
    INSERT INTO grade_audit(enrollment_id,old_grade,new_grade,actor_user_id) VALUES(p_enr,v_old,p_grade,p_user);
    COMMIT;
  END;
  PROCEDURE submit_section(p_user NUMBER, p_off NUMBER) IS
  BEGIN
    need(p_user,'LECTURER');
    UPDATE course_offerings SET status='SUBMITTED' WHERE offering_id=p_off AND status='OPEN'
      AND lecturer_id=(SELECT lecturer_id FROM lecturers WHERE user_id=p_user);
    one_row; COMMIT;
  END;
  PROCEDURE publish_section(p_user NUMBER, p_off NUMBER) IS
  BEGIN
    need(p_user,'REGISTRAR');
    UPDATE course_offerings SET status='PUBLISHED' WHERE offering_id=p_off AND status='SUBMITTED';
    one_row; COMMIT;
  END;
  PROCEDURE request_change(p_user NUMBER, p_enr NUMBER, p_grade NUMBER, p_reason VARCHAR2) IS
  BEGIN
    need(p_user,'REGISTRAR');
    INSERT INTO grade_change_requests(enrollment_id,proposed_grade,reason,requested_by)
      SELECT e.enrollment_id,p_grade,TRIM(p_reason),p_user FROM enrollments e
      JOIN course_offerings o ON o.offering_id=e.offering_id
      WHERE e.enrollment_id=p_enr AND o.status<>'OPEN';
    one_row; COMMIT;
  END;
  PROCEDURE approve_change(p_user NUMBER, p_req NUMBER) IS
    r grade_change_requests%ROWTYPE; v_old NUMBER;
  BEGIN
    need(p_user,'REGISTRAR');
    SELECT * INTO r FROM grade_change_requests
      WHERE request_id=p_req AND status='PENDING' AND requested_by<>p_user FOR UPDATE;
    SELECT grade INTO v_old FROM enrollments WHERE enrollment_id=r.enrollment_id FOR UPDATE;
    UPDATE enrollments SET grade=r.proposed_grade WHERE enrollment_id=r.enrollment_id;
    UPDATE grade_change_requests SET status='APPROVED',decided_by=p_user,decided_at=SYSTIMESTAMP WHERE request_id=p_req;
    INSERT INTO grade_audit(enrollment_id,old_grade,new_grade,actor_user_id,reason)
      VALUES(r.enrollment_id,v_old,r.proposed_grade,p_user,r.reason);
    COMMIT;
  END;
  PROCEDURE audit_log(p_user NUMBER, c OUT SYS_REFCURSOR) IS
  BEGIN
    need(p_user,'AUDITOR');
    OPEN c FOR SELECT * FROM grade_audit ORDER BY event_id DESC;
  END;
END;
/
GRANT EXECUTE ON ars_api TO app_user;
