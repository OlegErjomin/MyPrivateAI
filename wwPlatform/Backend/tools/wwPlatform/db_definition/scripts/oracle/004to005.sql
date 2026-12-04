create table wwDataPermissions(
  dataPermissionID number(10)   default -1 not null,
  aql            clob         null,
  userID         number(10)   null
)
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwDataPermissions  allocate extent
/



create table wwDataPermissionsDef(
  id             number(10)   not null,
  entity         varchar2(100 char) not null,
  title          varchar2(100 char) null,
  dataPermissions number(10)   not null,
  dataFilter     clob         null,
 constraint pk_wwDataPermissionsDef
        primary key (id)  /* defined as databasekey */ )
/



create sequence seq_wwDataPermissionsDef Start With 3601
/


create or replace trigger trg_id_wwDataPermissionsDef
  before insert on wwDataPermissionsDef
  for each row
  begin
    select seq_wwDataPermissionsDef.nextval into :new.id from dual;
  end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwDataPermissionsDef  allocate extent
/


update wwVersion set versionStr='0.05'
/