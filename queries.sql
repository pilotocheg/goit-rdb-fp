-- task 1
CREATE SCHEMA IF NOT EXISTS pandemic;

USE pandemic;

-- task 2
create table if not exists entity(
	id int primary key auto_increment not null,
    name varchar(50) not null,
    code varchar(10) not null
);

drop procedure if exists ReplaceColumnEmptyStrings;
delimiter //
create procedure ReplaceColumnEmptyStrings(in column_name text)
begin
	SET @sql = CONCAT(
        'UPDATE infectious_cases ',
        'SET ', column_name, ' = NULL ',
        'WHERE TRIM(', column_name, ') = '''';'
    );

    SET SQL_SAFE_UPDATES = 0;
    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
    SET SQL_SAFE_UPDATES = 1;
END //
delimiter ;

call ReplaceColumnEmptyStrings('Number_yaws');
call ReplaceColumnEmptyStrings('polio_cases');
call ReplaceColumnEmptyStrings('cases_guinea_worm');
call ReplaceColumnEmptyStrings('Number_rabies');
call ReplaceColumnEmptyStrings('Number_malaria');
call ReplaceColumnEmptyStrings('Number_hiv');
call ReplaceColumnEmptyStrings('Number_tuberculosis');
call ReplaceColumnEmptyStrings('Number_smallpox');
call ReplaceColumnEmptyStrings('Number_cholera_cases');

alter table infectious_cases
	modify column Year year not null,
    modify column Number_yaws int,
    modify column polio_cases int,
    modify column cases_guinea_worm int,
    modify column Number_rabies float,
    modify column Number_malaria float,
    modify column Number_hiv float,
    modify column Number_tuberculosis float,
    modify column Number_smallpox float,
    modify column Number_cholera_cases int,
	add column id int primary key auto_increment not null,
    add column entity_id int;
    
insert into entity(name, code)
select distinct Entity, Code from infectious_cases;

SET SQL_SAFE_UPDATES = 0;
update infectious_cases ic, entity e
set ic.entity_id = e.id
where e.name = ic.Entity and e.code = ic.Code;
SET SQL_SAFE_UPDATES = 1;

alter table infectious_cases
	drop column Entity,
    drop column Code,
    modify column entity_id int not null,
    add constraint FK_CaseEntity
	foreign key (entity_id) references entity(id);
    
-- task 3
select 
	entity_id,
    entity.name as name,
    entity.code as code,
    avg(Number_rabies) as avg_rabies,
    min(Number_rabies) as min_rabies,
    max(Number_rabies) as max_rabies,
    sum(Number_rabies) as sum_rabies
from (select * from infectious_cases where Number_rabies is not null) as ic
left join entity on entity.id = ic.entity_id
group by entity_id
order by avg_rabies desc
limit 10;

-- task 4
select 
	year,
    makedate(year, 1) as first_day_of_year,
    curdate() as curr_date,
    year(curdate()) - year(makedate(year, 1)) as diff_in_years
from infectious_cases;

-- task 5
drop function if exists DiffInYears;
delimiter //
create function DiffInYears(value year)
returns int
deterministic
no sql
begin
	return year(curdate()) - year(makedate(value, 1));
END //
delimiter ;

select DiffInYears(1990);