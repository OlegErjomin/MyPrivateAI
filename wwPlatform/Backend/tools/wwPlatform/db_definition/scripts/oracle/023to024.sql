create table wwSQLTestsParmValues(
  Id             number(10)   not null,
  QueryID        number(10)   not null, /* foreign key to wwSQLTests.Id */
  ParamValueList clob         not null,
 constraint pk_wwSQLTestsParmValues
        primary key (Id)  /* defined as databasekey */ )
/


comment on column wwSQLTestsParmValues.QueryID IS 'foreign key to wwSQLTests.Id'
/


create sequence seq_wwSQLTestsParmValues Start With 3601
/


create or replace trigger trg_id_wwSQLTestsParmValues
  before insert on wwSQLTestsParmValues
  for each row
  begin
    select seq_wwSQLTestsParmValues.nextval into :new.Id from dual;
  end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwSQLTestsParmValues  allocate extent
/

alter table wwSQLTestsParmValues add constraint wwSQLTestsParmValues_1_ref foreign key(QueryID) references wwSQLTests(Id);

update wwVersion set versionStr='0.24'
/
