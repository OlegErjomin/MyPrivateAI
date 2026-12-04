create table wwStatErrors(
  Id             number(10)   not null,
  QueryID        number(10)   not null,
  Error          varchar2(1024 char) not null,
 constraint pk_wwStatErrors
        primary key (Id)  /* defined as databasekey */ )
/



create sequence seq_wwStatErrors Start With 3601
/


create or replace trigger trg_id_wwStatErrors
  before insert on wwStatErrors
  for each row
  begin
    select seq_wwStatErrors.nextval into :new.Id from dual;
  end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwStatErrors  allocate extent
/

update wwVersion set versionStr='0.31'
/
