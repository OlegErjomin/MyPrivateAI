create table wwExport(
  Id             number(10)   not null,
  Name           varchar2(1024 char) not null,
  ExportContent  clob         not null,
  whenUpdated    date         not null,
 constraint pk_wwExport
        primary key (Id)  /* defined as databasekey */ )
/

create sequence seq_wwExport Start With 3601
/

create or replace trigger trg_id_wwExport
  before insert on wwExport
  for each row
  begin
    select seq_wwExport.nextval into :new.Id from dual;
  end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwExport  allocate extent
/

update wwVersion set versionStr='0.33'
/
