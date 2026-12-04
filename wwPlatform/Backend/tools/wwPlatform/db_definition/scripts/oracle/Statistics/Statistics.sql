CREATE TABLE wwStatAQL(
	Id number(10,0) not null,
	AQL clob not null,
    HASH varchar2(30 char) not null,
 constraint pk_wwStatAQL primary key(Id)
)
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
  execute immediate 'create unique index wwStatAQL_HASH on wwStatAQL(HASH)';
exception when others then null;
end;
/

CREATE TABLE wwStatSQL(
	Id number(10,0) not null,
	SQL clob not null,
    HASH varchar2(30 char) not null,
 constraint pk_wwStatSQL primary key (Id)
)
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
  execute immediate 'create unique index wwStatSQL_HASH on wwStatSQL(HASH)';
exception when others then null;
end;
/

CREATE TABLE wwStatistics(
	ID NUMBER(10,0) not null,
	AQLID NUMBER(10,0) not null,
	SQLID NUMBER(10,0) not null,
	Parameters clob not null,
	DataSourceID NUMBER(10,0) not null,
	UserID NUMBER(10,0) not null,
	WSID NUMBER(10,0) not null,
	WidgetID NUMBER(19,0) not null,
	startCall date not null,
	endCall date not null,
	queryTime REAL not null,
	succeeded NUMBER(5) not null,
 constraint pk_wwStatistics primary key (ID)
)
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

comment on column wwStatistics.AQLID IS 'foreign key to wwStatAQL.ID'
/
comment on column wwStatistics.SQLID IS 'foreign key to wwStatSQL.ID'
/
comment on column wwStatistics.UserID IS 'foreign key to wwUsers.USERID'
/
