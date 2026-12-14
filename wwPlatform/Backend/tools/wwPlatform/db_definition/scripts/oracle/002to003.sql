
/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwLogging  allocate extent
/


create table wwErrorLog(
  datetime       date         not null,
  level          number(10)   not null,
  username       varchar2(32 char),
  method         clob        ,
  msg            clob        
)
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwErrorLog  allocate extent
/

update wwVersion set versionStr='0.03'
/
