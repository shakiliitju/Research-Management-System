
CREATE VIEW vw_SupervisorStudentView AS
SELECT DISTINCT
    s.student_id,
    CONCAT(s.first_name,' ',s.last_name)                    AS student_name,
    CONCAT(LEFT(s.email,1),'***@',
           SUBSTRING_INDEX(s.email,'@',-1))                 AS email_masked,
    YEAR(s.enrollment_date)                                 AS enrollment_year,
    p.program_name,
    p.degree_level,
    d.department_name,
    CONCAT(f.first_name,' ',f.last_name)                    AS supervisor_name,
    rp.project_title,
    sp.project_role,
    sp.contribution_percentage
FROM Student s
JOIN Program p            ON s.program_id = p.program_id
JOIN Department d         ON p.department_id = d.department_id
LEFT JOIN Faculty f       ON s.supervisor_id = f.faculty_id
LEFT JOIN StudentProject sp ON s.student_id = sp.student_id
LEFT JOIN ResearchProject rp ON sp.project_id = rp.project_id
LEFT JOIN FacultyProject fp  ON rp.project_id = fp.project_id
WHERE
    s.supervisor_id = CAST(SUBSTRING_INDEX(@app_user, ':', -1) AS UNSIGNED)
    OR fp.faculty_id = CAST(SUBSTRING_INDEX(@app_user, ':', -1) AS UNSIGNED);



CREATE VIEW vw_SupervisorProjectView AS
SELECT
    rp.project_id,
    rp.project_title,
    rp.status,
    rp.start_date,
    rp.end_date,
    d.department_name,
    fp.supervision_role,
    (SELECT COUNT(*) FROM StudentProject sp
     WHERE sp.project_id = rp.project_id)                    AS num_students
FROM ResearchProject rp
JOIN Department d      ON rp.department_id = d.department_id
JOIN FacultyProject fp ON rp.project_id = fp.project_id
WHERE fp.faculty_id = CAST(SUBSTRING_INDEX(@app_user, ':', -1) AS UNSIGNED);

CREATE ROLE role_project_supervisor;

GRANT SELECT ON research_db.vw_SupervisorStudentView TO role_project_supervisor;
GRANT SELECT ON research_db.vw_SupervisorProjectView TO role_project_supervisor;


GRANT role_project_supervisor TO 'faculty_researcher'@'localhost';

INSERT INTO AccessRegister
    (faculty_id, role_name, approved_by, approved_date, expiry_date, purpose)
VALUES
    (1, 'role_project_supervisor', 'Registrar + RDGC',
     CURDATE(), DATE_ADD(CURDATE(), INTERVAL 12 MONTH),
     'Supervision of students on projects 1, 2, 13');

DELIMITER $$
CREATE EVENT IF NOT EXISTS ev_revoke_expired_supervisor
ON SCHEDULE EVERY 1 DAY
DO
BEGIN

END$$
DELIMITER ;

SET @app_user = 'fac:1'; 

SELECT * FROM vw_SupervisorStudentView;  
SELECT * FROM vw_SupervisorProjectView; 


SET @app_user = 'fac:2';
SELECT * FROM vw_SupervisorStudentView;  




