create database collegenoticemanagementdb;
use collegenoticemanagementdb;



create table users(
user_id int auto_increment primary key,
username varchar(100) not null unique,
user_password varchar(100) not null,
role enum('teacher','student') not null
);



create table notices(
notice_id int auto_increment primary key,
title varchar(255) not null,
content text not null,
created_by varchar(100) not null,
created_at timestamp default current_timestamp
);


-- Register User Procedure
delimiter $$
create procedure registeruser(in u_name varchar(100),in u_ps varchar(100),in u_role varchar(100))
begin

declare userexist int default 0;

declare continue handler for sqlexception
begin
select 'database error,user registration failed' as message;
end;

select count(*) into userexist from users where username=u_name;

if u_name = '' or u_ps = '' or u_role = '' then
select 'fill all fields' as message;
elseif u_role not in('teacher','student') then
select 'invalid role' as message;
elseif userexist > 0 then
select 'username already exists' as message;
else
insert into users(username,user_password,role)
values(u_name,u_ps,u_role);
select 'user registered successfully' as message;
select * from users;
end if;

end $$
delimiter ;

call registeruser('hey','yoo','teacher');
call registeruser('ram','1234','student');


-- User Login Procedure
delimiter $$
create procedure userlogin(in u_name varchar(100),in u_ps varchar(100),in u_role varchar(100),
out logged_user varchar(100))

begin
declare num int default 0;

if u_name='' or u_ps='' or u_role='' then
select 'fill all fields' as message;
else
select count(*) into num from users where username = u_name and user_password = u_ps 
and role = u_role;

if num=1 then
set logged_user=u_name;
select 'login successful' as message;
select user_id, username, role from users where username = u_name;
else
select 'invalid username,password or role' as message;
end if;
end if;

end $$
delimiter ;

set @logged_user='';
call userlogin('hey','yoo','teacher',@logged_user);
select @logged_user;


-- Check Permission Procedure
delimiter $$
create procedure checkpermission(in u_name varchar(100),in u_action varchar(100))
begin
declare u_role varchar(100);
declare errormsg varchar(255);

select role into u_role
from users
where username=u_name;

if u_role='teacher' then
select concat('permission granted for ',u_action) as message;
else
set errormsg=concat('permission denied : ',u_role,' cannot ',u_action,' notices');
select errormsg as message;

signal sqlstate '45000'
set message_text=errormsg;
end if;
end $$
delimiter ;

drop procedure checkpermission;
drop procedure createnotice;


-- Create Notice Procedure
delimiter $$
create procedure createnotice(in n_title varchar(255),in n_content text,in u_username varchar(100))
begin

if n_title='' or n_content='' or u_username='' then
select 'fill all fields' as message;
else
call checkpermission(u_username,'create');
insert into notices(title,content,created_by)
values(n_title,n_content,u_username);
select 'notice created successfully' as message;
select * from notices;
end if;

end $$
delimiter ;

call createnotice('exam notice','exam starts tomorrow','hey');
call createnotice('holiday notice','college closed tomorrow','ram');


-- View Notice Procedure
delimiter $$
create procedure viewnotices()
begin
declare noticecount int default 0;
select count(*) into noticecount
from notices;

if noticecount>0 then
select 'notice found' as message;
select notice_id,title, content, created_by, created_at from notices;
else
select 'no notices found' as message;
end if;

end $$
delimiter ;

call viewnotices();


-- 
-- Update Notice Procedure

delimiter $$
create procedure updatenotice(in n_id int,in n_title varchar(255),
in n_content text,in u_username varchar(100))

begin

declare noticeexist int default 0;
select count(*) into noticeexist
from notices
where notice_id=n_id;

if noticeexist=0 then
select 'notice not found' as message;
else
call checkpermission(u_username,'update');
update notices set title = n_title, content = n_content where notice_id = n_id;
select 'notice updated successfully' as message;
select * from notices;
end if;

end $$
delimiter ;

call updatenotice(1,'updated exam notice','exam postponed','hey');
call updatenotice(1,'changed title','changed content','ram');



-- Delete Notice Procedure
delimiter $$

create procedure deletenotice(in n_id int,in u_username varchar(100))
begin
declare noticeexist int default 0;

select count(*) into noticeexist from notices where notice_id = n_id;

if noticeexist=0 then
select 'notice not found' as message;
else
call checkpermission(u_username,'delete');
delete from notices where notice_id = n_id;
select 'notice deleted successfully' as message;
select * from notices;
end if;

end $$
delimiter ;

call deletenotice(1,'hey');
call deletenotice(1,'ram');
call viewnotices();