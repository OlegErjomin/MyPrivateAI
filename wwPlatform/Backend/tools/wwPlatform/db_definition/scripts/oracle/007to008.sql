

create table wwDataSources(
  Id             number(10)   not null,
  Name           varchar2(100 char) not null,
  ConnectionString varchar2(1024 char) not null,
  TimeZone       varchar2(1024 char) not null,
 constraint pk_wwDataSources
        primary key (Id)  /* defined as databasekey */ )
/



create sequence seq_wwDataSources Start With 3601
/


create or replace trigger trg_id_wwDataSources
  before insert on wwDataSources
  for each row
  begin
    select seq_wwDataSources.nextval into :new.Id from dual;
  end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwDataSources  allocate extent
/


update wwVersion set versionStr='0.08'
/
