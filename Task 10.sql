CREATE TABLE AuditLog (
    audit_id          BIGINT       NOT NULL AUTO_INCREMENT,
    db_user           VARCHAR(100) NOT NULL DEFAULT (CURRENT_USER()),
    operation         VARCHAR(10)  NOT NULL,      
    table_name        VARCHAR(60)  NOT NULL,
    record_pk         VARCHAR(100) NOT NULL,     
    old_value         TEXT,
    new_value         TEXT,
    change_time       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (audit_id),
    CONSTRAINT chk_audit_op CHECK (operation IN ('INSERT','UPDATE','DELETE'))
) ENGINE=InnoDB;

SET @app_user = 'faculty:ahmed.alfarsi';

DROP FUNCTION IF EXISTS fn_current_app_user;
DELIMITER $$
CREATE FUNCTION fn_current_app_user()
RETURNS VARCHAR(100)
NOT DETERMINISTIC
NO SQL
BEGIN
    RETURN COALESCE(@app_user, CURRENT_USER());
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_student_audit_insert;
DROP TRIGGER IF EXISTS trg_student_audit_update;
DROP TRIGGER IF EXISTS trg_student_audit_delete;
DELIMITER $$

CREATE TRIGGER trg_student_audit_insert
AFTER INSERT ON Student
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (db_user, operation, table_name, record_pk, old_value, new_value)
    VALUES (fn_current_app_user(), 'INSERT', 'Student', CAST(NEW.student_id AS CHAR),
            NULL,
            CONCAT('name=', NEW.first_name,' ',NEW.last_name,
                   '; email=', NEW.email,
                   '; status=', NEW.academic_status,
                   '; program=', NEW.program_id,
                   '; supervisor=', COALESCE(NEW.supervisor_id,'NULL')));
END$$

CREATE TRIGGER trg_student_audit_update
AFTER UPDATE ON Student
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (db_user, operation, table_name, record_pk, old_value, new_value)
    VALUES (fn_current_app_user(), 'UPDATE', 'Student', CAST(NEW.student_id AS CHAR),
            CONCAT('name=', OLD.first_name,' ',OLD.last_name,
                   '; email=', OLD.email,
                   '; phone=', COALESCE(OLD.phone,'NULL'),
                   '; status=', OLD.academic_status,
                   '; program=', OLD.program_id,
                   '; supervisor=', COALESCE(OLD.supervisor_id,'NULL')),
            CONCAT('name=', NEW.first_name,' ',NEW.last_name,
                   '; email=', NEW.email,
                   '; phone=', COALESCE(NEW.phone,'NULL'),
                   '; status=', NEW.academic_status,
                   '; program=', NEW.program_id,
                   '; supervisor=', COALESCE(NEW.supervisor_id,'NULL')));
END$$

CREATE TRIGGER trg_student_audit_delete
AFTER DELETE ON Student
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (db_user, operation, table_name, record_pk, old_value, new_value)
    VALUES (fn_current_app_user(), 'DELETE', 'Student', CAST(OLD.student_id AS CHAR),
            CONCAT('name=', OLD.first_name,' ',OLD.last_name,
                   '; email=', OLD.email,
                   '; phone=', COALESCE(OLD.phone,'NULL'),
                   '; status=', OLD.academic_status,
                   '; program=', OLD.program_id,
                   '; supervisor=', COALESCE(OLD.supervisor_id,'NULL')),
            NULL);
END$$

DELIMITER ;


DROP TRIGGER IF EXISTS trg_funding_audit_insert;
DROP TRIGGER IF EXISTS trg_funding_audit_update;
DROP TRIGGER IF EXISTS trg_funding_audit_delete;
DELIMITER $$

CREATE TRIGGER trg_funding_audit_insert
AFTER INSERT ON Funding
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (db_user, operation, table_name, record_pk, old_value, new_value)
    VALUES (fn_current_app_user(), 'INSERT', 'Funding', CAST(NEW.funding_id AS CHAR),
            NULL,
            CONCAT('project=', NEW.project_id,
                   '; source=', NEW.source_id,
                   '; amount=', NEW.funding_amount,
                   '; date=', NEW.funding_date));
END$$

CREATE TRIGGER trg_funding_audit_update
AFTER UPDATE ON Funding
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (db_user, operation, table_name, record_pk, old_value, new_value)
    VALUES (fn_current_app_user(), 'UPDATE', 'Funding', CAST(NEW.funding_id AS CHAR),
            CONCAT('project=', OLD.project_id,
                   '; source=', OLD.source_id,
                   '; amount=', OLD.funding_amount,
                   '; date=', OLD.funding_date),
            CONCAT('project=', NEW.project_id,
                   '; source=', NEW.source_id,
                   '; amount=', NEW.funding_amount,
                   '; date=', NEW.funding_date));
END$$

CREATE TRIGGER trg_funding_audit_delete
AFTER DELETE ON Funding
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (db_user, operation, table_name, record_pk, old_value, new_value)
    VALUES (fn_current_app_user(), 'DELETE', 'Funding', CAST(OLD.funding_id AS CHAR),
            CONCAT('project=', OLD.project_id,
                   '; source=', OLD.source_id,
                   '; amount=', OLD.funding_amount,
                   '; date=', OLD.funding_date),
            NULL);
END$$

DELIMITER ;


DROP TRIGGER IF EXISTS trg_project_audit_insert;
DROP TRIGGER IF EXISTS trg_project_audit_update;
DROP TRIGGER IF EXISTS trg_project_audit_delete;
DROP TRIGGER IF EXISTS trg_publication_audit_insert;
DROP TRIGGER IF EXISTS trg_publication_audit_update;
DROP TRIGGER IF EXISTS trg_publication_audit_delete;
DELIMITER $$

CREATE TRIGGER trg_project_audit_insert AFTER INSERT ON ResearchProject FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (db_user, operation, table_name, record_pk, old_value, new_value)
    VALUES (fn_current_app_user(),'INSERT','ResearchProject',CAST(NEW.project_id AS CHAR),NULL,
            CONCAT('title=',NEW.project_title,'; status=',NEW.status,
                   '; start=',NEW.start_date,'; end=',COALESCE(NEW.end_date,'NULL'),
                   '; dept=',NEW.department_id,'; lead=',COALESCE(NEW.lead_faculty_id,'NULL')));
END$$

CREATE TRIGGER trg_project_audit_update AFTER UPDATE ON ResearchProject FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (db_user, operation, table_name, record_pk, old_value, new_value)
    VALUES (fn_current_app_user(),'UPDATE','ResearchProject',CAST(NEW.project_id AS CHAR),
            CONCAT('title=',OLD.project_title,'; status=',OLD.status,
                   '; start=',OLD.start_date,'; end=',COALESCE(OLD.end_date,'NULL'),
                   '; dept=',OLD.department_id,'; lead=',COALESCE(OLD.lead_faculty_id,'NULL')),
            CONCAT('title=',NEW.project_title,'; status=',NEW.status,
                   '; start=',NEW.start_date,'; end=',COALESCE(NEW.end_date,'NULL'),
                   '; dept=',NEW.department_id,'; lead=',COALESCE(NEW.lead_faculty_id,'NULL')));
END$$

CREATE TRIGGER trg_project_audit_delete AFTER DELETE ON ResearchProject FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (db_user, operation, table_name, record_pk, old_value, new_value)
    VALUES (fn_current_app_user(),'DELETE','ResearchProject',CAST(OLD.project_id AS CHAR),
            CONCAT('title=',OLD.project_title,'; status=',OLD.status,
                   '; start=',OLD.start_date,'; end=',COALESCE(OLD.end_date,'NULL'),
                   '; dept=',OLD.department_id,'; lead=',COALESCE(OLD.lead_faculty_id,'NULL')),NULL);
END$$

CREATE TRIGGER trg_publication_audit_insert AFTER INSERT ON Publication FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (db_user, operation, table_name, record_pk, old_value, new_value)
    VALUES (fn_current_app_user(),'INSERT','Publication',CAST(NEW.publication_id AS CHAR),NULL,
            CONCAT('title=',NEW.title,'; type=',NEW.publication_type,
                   '; year=',NEW.publication_year,'; doi=',COALESCE(NEW.doi,'NULL'),
                   '; journal=',COALESCE(NEW.journal_name,'NULL')));
END$$

CREATE TRIGGER trg_publication_audit_update AFTER UPDATE ON Publication FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (db_user, operation, table_name, record_pk, old_value, new_value)
    VALUES (fn_current_app_user(),'UPDATE','Publication',CAST(NEW.publication_id AS CHAR),
            CONCAT('title=',OLD.title,'; type=',OLD.publication_type,
                   '; year=',OLD.publication_year,'; doi=',COALESCE(OLD.doi,'NULL'),
                   '; journal=',COALESCE(OLD.journal_name,'NULL')),
            CONCAT('title=',NEW.title,'; type=',NEW.publication_type,
                   '; year=',NEW.publication_year,'; doi=',COALESCE(NEW.doi,'NULL'),
                   '; journal=',COALESCE(NEW.journal_name,'NULL')));
END$$

CREATE TRIGGER trg_publication_audit_delete AFTER DELETE ON Publication FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (db_user, operation, table_name, record_pk, old_value, new_value)
    VALUES (fn_current_app_user(),'DELETE','Publication',CAST(OLD.publication_id AS CHAR),
            CONCAT('title=',OLD.title,'; type=',OLD.publication_type,
                   '; year=',OLD.publication_year,'; doi=',COALESCE(OLD.doi,'NULL'),
                   '; journal=',COALESCE(OLD.journal_name,'NULL')),NULL);
END$$

DELIMITER ;



DROP TRIGGER IF EXISTS trg_auditlog_no_update;
DROP TRIGGER IF EXISTS trg_auditlog_no_delete;
DELIMITER $$
CREATE TRIGGER trg_auditlog_no_update BEFORE UPDATE ON AuditLog FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'AuditLog is append-only; UPDATE is not permitted.';
END$$

CREATE TRIGGER trg_auditlog_no_delete BEFORE DELETE ON AuditLog FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'AuditLog is append-only; DELETE is not permitted.';
END$$
DELIMITER ;


CREATE OR REPLACE VIEW vw_AuditTrail AS
SELECT
    audit_id,
    db_user,
    operation,
    table_name,
    record_pk,
    old_value,
    new_value,
    change_time,
    DATE(change_time)   AS change_date,
    TIME(change_time)   AS change_time_only
FROM AuditLog
ORDER BY audit_id DESC;

GRANT SELECT ON vw_AuditTrail TO role_auditor;



SET @app_user = 'research_admin:mona.rahman';

INSERT INTO Student (student_id, first_name, last_name, email, program_id, supervisor_id)
VALUES (99, 'Test', 'Student', 'test.student99@student.edu', 1, 1);

UPDATE Student SET academic_status = 'Suspended' WHERE student_id = 99;

UPDATE ResearchProject SET status = 'Completed' WHERE project_id = 2;

INSERT INTO Funding (funding_id, project_id, source_id, funding_amount, funding_date)
VALUES (900, 1, 1, 50000.00, CURDATE());

UPDATE Funding SET funding_amount = 60000.00 WHERE funding_id = 900;

UPDATE Publication SET journal_name = 'Updated Journal' WHERE publication_id = 1;

SELECT audit_id, db_user, operation, table_name, record_pk, change_time
FROM AuditLog
WHERE table_name IN ('Student','ResearchProject','Funding','Publication')
ORDER BY audit_id DESC
LIMIT 20;



