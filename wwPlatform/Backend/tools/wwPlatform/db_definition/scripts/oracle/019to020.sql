DROP TABLE wwWSUsage
/


create table wwWSUsage(
  UserID         number(10)   not null,
  WSID           number(10)   not null,
  Time           date         not null
)
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwWSUsage  allocate extent
/

update wwVersion set versionStr='0.19'
/
