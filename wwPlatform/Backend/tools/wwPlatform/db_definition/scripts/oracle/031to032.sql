
DELETE FROM wwStatistics
/

DELETE FROM wwStatAQL
/

DELETE FROM wwStatSQL
/

DELETE FROM wwStatErrors
/

create table wwStatParams(
  Id             number(10)   not null,
  Params         clob         not null,
  Hash           varchar2(30 char) not null,
 constraint pk_wwStatParams
        primary key (Id)  /* defined as databasekey */ )
/

create sequence seq_wwStatParams Start With 3601
/

create or replace trigger trg_id_wwStatParams
  before insert on wwStatParams
  for each row
  begin
    select seq_wwStatParams.nextval into :new.Id from dual;
  end;
/

/*  candidate key  */
begin
  execute immediate 'create unique index wwStatParams_Hash on wwStatParams(Hash)';
exception when others then null;
end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwStatParams  allocate extent
/

ALTER TABLE wwStatistics DROP COLUMN Parameters
/

ALTER TABLE wwStatistics DROP COLUMN endCall
/

ALTER TABLE wwStatistics ADD ParamID NUMBER(10) not null
/

update wwVersion set versionStr='0.32'
/
