/*
 * DATABASE SETUP - SESSION 15 EXAM
 * Database: StudentManagement
 */

drop database if exists StudentManagement;
create database StudentManagement;
use StudentManagement;

-- =============================================
-- 1. TABLE STRUCTURE
-- =============================================

-- Table: Students
create table Students (
    StudentID char(5) primary key,
    FullName varchar(50) not null,
    TotalDebt decimal(10,2) default 0
);

-- Table: Subjects
create table Subjects (
    SubjectID char(5) primary key,
    SubjectName varchar(50) not null,
    Credits int check (Credits > 0)
);

-- Table: Grades
create table Grades (
    StudentID char(5),
    SubjectID char(5),
    Score decimal(4,2) check (Score between 0 and 10),
    primary key (StudentID, SubjectID),
    foreign key (StudentID) references Students(StudentID),
    foreign key (SubjectID) references Subjects(SubjectID)
);

-- Table: GradeLog
create table GradeLog (
    LogID int auto_increment primary key,
    StudentID char(5),
    OldScore decimal(4,2),
    NewScore decimal(4,2),
    ChangeDate datetime default current_timestamp
);

-- câu 1

delimiter $$

create trigger tg_CheckScore
before insert on Grades
for each row
begin
    if new.Score < 0 then
        set new.Score = 0;
    elseif new.Score > 10 then
        set new.Score = 10;
    end if;
end$$

delimiter ;

-- câu 2

start transaction;

insert into Students (StudentID, FullName)
values ('SV02', 'Ha Bich Ngoc');

update Students
set TotalDebt = 5000000
where StudentID = 'SV02';

commit;


-- câu 3

delimiter $$

create trigger tg_LogGradeUpdate
after update on Grades
for each row
begin
    if old.Score <> new.Score then
        insert into GradeLog (StudentID, OldScore, NewScore, ChangeDate)
        values (old.StudentID, old.Score, new.Score, now());
    end if;
end$$

delimiter ;

-- câu 4

delimiter $$

create procedure sp_PayTuition()
begin
    start transaction;

    update Students
    set TotalDebt = TotalDebt - 2000000
    where StudentID = 'SV01';

    if (select TotalDebt from Students where StudentID = 'SV01') < 0 then
        rollback;
    else
        commit;
    end if;
end$$

delimiter ;

-- câu 5

delimiter $$

create trigger tg_PreventPassUpdate
before update on Grades
for each row
begin
    if old.Score >= 4.0 then
        signal sqlstate '45000'
        set message_text = 'Sinh vien da qua mon, khong duoc phep sua diem';
    end if;
end$$

delimiter ;

-- câu 6

delimiter $$

create procedure sp_DeleteStudentGrade(
    in p_StudentID char(5),
    in p_SubjectID char(5)
)
begin
    start transaction;

    insert into GradeLog (StudentID, OldScore, NewScore, ChangeDate)
    select StudentID, Score, null, now()
    from Grades
    where StudentID = p_StudentID
      and SubjectID = p_SubjectID;

    delete from Grades
    where StudentID = p_StudentID
      and SubjectID = p_SubjectID;

    if row_count() = 0 then
        rollback;
    else
        commit;
    end if;
end$$

delimiter ;

-- =============================================
-- 2. SEED DATA
-- =============================================

-- Insert Students
insert into Students (StudentID, FullName, TotalDebt) values 
('SV01', 'Ho Khanh Linh', 5000000),
('SV03', 'Tran Thi Khanh Huyen', 0);

-- Insert Subjects
insert into Subjects (SubjectID, SubjectName, Credits) values 
('SB01', 'Co so du lieu', 3),
('SB02', 'Lap trinh Java', 4),
('SB03', 'Lap trinh C', 3);

-- Insert Grades
insert into Grades (StudentID, SubjectID, Score) values 
('SV01', 'SB01', 8.5), -- Passed
('SV03', 'SB02', 3.0); -- Failed

-- End of File
