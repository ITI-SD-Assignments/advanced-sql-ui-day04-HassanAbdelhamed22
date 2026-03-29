-- Q1
insert into students (first_name, last_name, email, nationality)
values ('Ramy', 'Abdelhamed', 'ramy@iti.com', null)

select first_name,
 	   last_name,
	   coalesce(nationality, 'Unknown') as nationality
from students

-- Q2
insert into students (first_name, last_name, email, gpa)
values ('Mazen', 'Abdelhamed', 'mazen@iti.com', 0.0)

select first_name,
 	   last_name,
	   gpa as real_gpa,
	   nullif(gpa, 0.0) as cleaned_gpa
from students

-- Q3
select first_name,
 	   last_name,
	   coalesce(nullif(gpa, 0.0)::text, 'Not Evaluated') as gpa_status
from students

-- Bonus
select d.dept_name,
	   count(s.student_id) as student_count,
	   coalesce(sum(s.gpa) / nullif(count(s.student_id), 0), 0) as avg_gpa
from departments d
left join students s
	on d.dept_id = s.dept_id
group by d.dept_name

-- Q4
create temp table temp_course_stats as
select c.course_code,
	   c.course_name,
	   count(e.student_id) as enrolled_count,
	   avg(e.grade) as avg_grade
from courses c
left join enrollments e
	on c.course_id = e.course_id
group by c.course_code, c.course_name


select * from temp_course_stats where avg_grade > 75

-- Q5
create index idx_students_dept_id on students(dept_id)

-- Q6
create unique index idx_students_email on students(email)

insert into students (first_name, last_name, email, nationality)
values ('Ramy', 'Abdelhamed', 'ramy@iti.com', null)

-- Q7
create index idx_prof_salary_active on professors(salary)
where is_active = true

-- Q8
create view v_student_details as
select
	s.student_id,
	concat(s.first_name, s.last_name) as full_name,
	s.email,
    s.gpa,
    d.dept_name,
    f.faculty_name
from students s
join departments d on s.dept_id = d.dept_id
join faculties f on d.faculty_id = f.faculty_id;


select * from v_student_details
where student_id in (select student_id from students where dept_id = 3)

-- Q9
create table enrollment_audit (
	audit_id serial primary key,
    student_id int,
    old_grade numeric,
    new_grade numeric,
    changed_at timestamptz default now(),
    changed_by TEXT default current_user
)

---
create or replace function log_grade_change()
returns trigger 
as $$ 
begin
	if old.grade is distinct from new.grade then
		insert into enrollment_audit (student_id, old_grade, new_grade)
		values (old.student_id, old.grade, new.grade);
	end if;

	return new; 
end; 
$$ language plpgsql;

---
create trigger trg_grade_change 
before update on enrollments 
for each row 
execute function log_grade_change();

-- Q10
select * from enrollments
update enrollments set grade = 80 where student_id = 1 and course_id = 1

select * from enrollment_audit

-- Q11
create or replace function fix_salary()
returns trigger 
as $$ 
begin 
	if new.salary is null or new.salary < 5000 then
		new.salary := 5000;
	end if;

	return new; 
end; 
$$ language plpgsql;

---
create trigger trg_fix_salary 
before insert on professors 
for each row 
execute function fix_salary();

---
insert into professors (first_name, last_name, email, dept_id)
values ('xy', 'z', 'xyz@iti.com', 3)

insert into professors (first_name, last_name, email, salary, dept_id)
values ('rvv', 'vr', 'rvv@iti.com', 3000, 3)

select first_name, last_name, email, salary, dept_id
from professors where salary <= 5000

-- Q12
CREATE TABLE IF NOT EXISTS salary_log ( 
	log_id SERIAL PRIMARY KEY, 
	prof_id INTEGER, 
	old_salary NUMERIC, 
	new_salary NUMERIC, 
	changed_by TEXT DEFAULT CURRENT_USER, 
	changed_at TIMESTAMPTZ DEFAULT NOW() 
);

begin;

-- 1) insert log
insert into salary_log (prof_id, old_salary, new_salary)
select prof_id,
	   salary,
	   salary * 1.10
from professors where dept_id = 1;

-- 2) update salary
update professors
set salary = salary * 1.10
where dept_id = 1;

-- 3) verify
select * from professors where dept_id = 1;
select * from salary_log;

commit;

-- Q13
begin;

delete from enrollments 
where student_id = 1;

select * from enrollments where student_id = 1;

rollback;

select * from enrollments where student_id = 1;

-- Q14
select * from faculties

begin;

update faculties
set budget = budget + 500000
where faculty_id = 1;

savepoint sp1;

update faculties
set budget = budget + 500000
where faculty_id = 2;

rollback to savepoint sp1;

commit

-- Q 15
create role uni_readonly;
create role uni_readwrite;

grant select on all tables in schema public to uni_readonly;

grant select , insert , update , delete 
on all tables in schema public 
to uni_readwrite ;

create role test_user login password '1234';

grant uni_readonly to test_user;
grant uni_readwrite to test_user;

set role uni_readonly;

select * from students

insert into students (first_name, last_name, email)
values ('Test', 'User', 'test@test.com');

reset role;

-- Q16
revoke delete on students from uni_readwrite;

select 
    grantee,
    privilege_type
from information_schema.role_table_grants
where table_name = 'students';

revoke all privileges on students from uni_readonly





