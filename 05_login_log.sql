WHENEVER SQLERROR EXIT FAILURE
ALTER SESSION SET CONTAINER=FREEPDB1;
CREATE OR REPLACE TRIGGER ars_owner.log_login_ok
AFTER UPDATE OF failed_attempts ON ars_owner.app_users
FOR EACH ROW WHEN (NEW.failed_attempts = 0 AND NEW.locked_until IS NULL)
BEGIN
  INSERT INTO ars_owner.security_events(actor,event_type,outcome) VALUES(:NEW.username,'LOGIN','SUCCESS');
END;
/
