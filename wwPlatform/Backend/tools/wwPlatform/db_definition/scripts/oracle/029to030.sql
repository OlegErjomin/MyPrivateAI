create table wwStatAQL(
  Id             number(10)   not null,
  AQL            clob         not null,
  Hash           varchar2(30 char) not null,
 constraint pk_wwStatAQL
        primary key (Id)  /* defined as databasekey */ )
/



create sequence seq_wwStatAQL Start With 3601
/


create or replace trigger trg_id_wwStatAQL
  before insert on wwStatAQL
  for each row
  begin
    select seq_wwStatAQL.nextval into :new.Id from dual;
  end;
/


/*  candidate key  */
begin
  execute immediate 'create unique index wwStatAQL_Hash on wwStatAQL(Hash)';
exception when others then null;
end;
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwStatAQL  allocate extent
/



create table wwStatSQL(
  Id             number(10)   not null,
  SQL            clob         not null,
  Hash           varchar2(30 char) not null,
 constraint pk_wwStatSQL
        primary key (Id)  /* defined as databasekey */ )
/



create sequence seq_wwStatSQL Start With 3601
/


create or replace trigger trg_id_wwStatSQL
  before insert on wwStatSQL
  for each row
  begin
    select seq_wwStatSQL.nextval into :new.Id from dual;
  end;
/


/*  candidate key  */
begin
  execute immediate 'create unique index wwStatSQL_Hash on wwStatSQL(Hash)';
exception when others then null;
end;
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwStatSQL  allocate extent
/


create table wwStatistics(
  ID             number(10)   not null,
  AQLID          number(10)   not null, /* foreign key to wwStatAQL.Id */
  SQLID          number(10)   not null, /* foreign key to wwStatSQL.Id */
  Parameters     clob         not null,
  DataSourceID   number(10)   not null,
  UserID         number(10)   not null, /* foreign key to wwUsers.userId */
  WSID           number(10)   not null,
  WidgetID       number(19,0)   not null,
  startCall      date         not null,
  endCall        date         not null,
  queryTime      real  	      not null,
  succeeded      number(5)    not null,
 constraint pk_wwStatistics
        primary key (ID)  /* defined as databasekey */ )
/


comment on column wwStatistics.AQLID IS 'foreign key to wwStatAQL.Id'
/


comment on column wwStatistics.SQLID IS 'foreign key to wwStatSQL.Id'
/


comment on column wwStatistics.UserID IS 'foreign key to wwUsers.userId'
/


create sequence seq_wwStatistics Start With 3601
/


create or replace trigger trg_id_wwStatistics
  before insert on wwStatistics
  for each row
  begin
    select seq_wwStatistics.nextval into :new.ID from dual;
  end;
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwStatistics  allocate extent
/


update wwVersion set versionStr='0.30'
/
