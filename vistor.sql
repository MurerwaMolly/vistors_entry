#VISITORS ENTRY MANAGEMENT SYSTEM
//1.Step 1 – Connect as SYS

=>sqlplus sys/Student123 as sysdba

//2.Step 2 – Switch into PDB

=>ALTER SESSION SET CONTAINER = XEPDB1;

//3.Step 3 – Connect to Project User

CONNECT visitor_db/Visitor123@//localhost:1521/XEPDB1;

//Step 4 – Check Existing Tables

=>SELECT table_name FROM user_tables;
//Step 5 – Enable Output (Important When Testing PL/SQL)
SET SERVEROUTPUT ON;
//Step 6 – Check PL/SQL Errors
SHOW ERRORS;
SHOW ERRORS PACKAGE visitor_mgmt_pkg;
SHOW ERRORS TRIGGER trg_block_holiday_checkin;
//Step 7 – Test Check-In Procedure
DECLARE
  v_visit_id NUMBER;
BEGIN
  visitor_mgmt_pkg.check_in_visitor(
    p_visitor_id => 1,
    p_staff_id   => 1,
    p_reason     => 'Meeting',
    p_created_by => 'admin',
    p_visit_id   => v_visit_id
  );
  DBMS_OUTPUT.put_line('Visit ID = ' || v_visit_id);
END;
/
//Step 8 – Test Pass Generation
DECLARE
  v_pass NUMBER;
BEGIN
  visitor_mgmt_pkg.generate_pass(1, v_pass);
  DBMS_OUTPUT.put_line('Generated Pass = ' || v_pass);
END;
/
//Step 9 – Test Check-Out
BEGIN
  visitor_mgmt_pkg.check_out_visitor(1, 'admin');
END;
/
//Step 10 – View Audit Logs
SELECT * FROM audit_log ORDER BY id DESC;


//BUSINESS INTELLIGENCE (BI) QUERIES


//1Visitors Today
SELECT COUNT(*) AS total_today
FROM visit_log
WHERE TRUNC(checkin_time) = TRUNC(SYSDATE);
//2 Active Visitors
SELECT COUNT(*) FROM visit_log WHERE status = 'ACTIVE';
//3 Most Visited Staff
SELECT s.first_name, s.last_name, COUNT(l.id) AS total_visits
FROM staff s
JOIN visit_log l ON l.host_staff_id = s.id
GROUP BY s.first_name, s.last_name
ORDER BY total_visits DESC;
//4 4 Daily Visitors
SELECT TRUNC(checkin_time) AS date, COUNT(*) AS total
FROM visit_log
GROUP BY TRUNC(checkin_time)
ORDER BY date;
// 5 Hourly Visits
SELECT TO_CHAR(checkin_time, 'HH24') AS hour, COUNT(*) AS total
FROM visit_log
GROUP BY TO_CHAR(checkin_time, 'HH24')
ORDER BY hour;
//6 Frequent Visitors
SELECT v.first_name, v.last_name, COUNT(*) AS total
FROM visitors v
JOIN visit_log l ON v.id = l.visitor_id
GROUP BY v.first_name, v.last_name
ORDER BY total DESC;
//




