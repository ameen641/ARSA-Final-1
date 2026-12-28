WHENEVER SQLERROR EXIT FAILURE
ALTER SESSION SET CONTAINER=FREEPDB1;
CREATE OR REPLACE PROCEDURE ars_owner.security_log(p_user NUMBER, c OUT SYS_REFCURSOR) AS n NUMBER;
BEGIN
  SELECT COUNT(*) INTO n FROM ars_owner.app_users WHERE user_id=p_user AND app_role='AUDITOR' AND active=1;
  IF n=0 THEN raise_application_error(-20001,'Access denied'); END IF;
  OPEN c FOR SELECT actor, outcome, event_time FROM ars_owner.security_events WHERE event_type='LOGIN' ORDER BY event_id DESC;
END;
/
GRANT EXECUTE ON ars_owner.security_log TO app_user;
