DROP TABLE wwDBTableCounters
/

create table wwDBTableCounters(
  TableName      varchar2(30 char) not null,
  counter        number(10)   not null,
 constraint pk_wwDBTableCounters
        primary key (TableName)  /* defined as databasekey */ )
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwDBTableCounters  allocate extent
/

INSERT INTO wwAppPermissions (groupOrUserID,permissionId) VALUES (-2,16)
/

update wwVersion set versionStr='0.06'
/
