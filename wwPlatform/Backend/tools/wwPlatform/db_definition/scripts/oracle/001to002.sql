create table wwAppPermissions(
  id             number(10)   not null,
  name           varchar2(64 char) not null,
  label          varchar2(255 char) not null,
 constraint pk_wwAppPermissions
        primary key (id)  /* defined as databasekey */ )
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwAppPermissions  allocate extent
/



create table wwGlobalPermissions(
  groupOrUserID  number(10)   not null,
  permissionId   number(10)   not null,
 constraint pk_wwGlobalPermissions
        primary key (groupOrUserID, permissionId)  /* defined as databasekey */ )
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwGlobalPermissions  allocate extent
/

INSERT INTO wwGlobalPermissions (groupOrUserID,permissionId) VALUES (-2,1)
/
INSERT INTO wwGlobalPermissions (groupOrUserID,permissionId) VALUES (-2,2)
/
INSERT INTO wwGlobalPermissions (groupOrUserID,permissionId) VALUES (-2,3)
/
INSERT INTO wwGlobalPermissions (groupOrUserID,permissionId) VALUES (-2,4)
/
INSERT INTO wwGlobalPermissions (groupOrUserID,permissionId) VALUES (-2,5)
/
INSERT INTO wwGlobalPermissions (groupOrUserID,permissionId) VALUES (-2,6)
/
INSERT INTO wwGlobalPermissions (groupOrUserID,permissionId) VALUES (-2,7)
/
INSERT INTO wwGlobalPermissions (groupOrUserID,permissionId) VALUES (-2,8)
/
INSERT INTO wwGlobalPermissions (groupOrUserID,permissionId) VALUES (-2,9)
/
INSERT INTO wwGlobalPermissions (groupOrUserID,permissionId) VALUES (-2,10)
/
INSERT INTO wwGlobalPermissions (groupOrUserID,permissionId) VALUES (-2,11)
/
INSERT INTO wwGlobalPermissions (groupOrUserID,permissionId) VALUES (-2,12)
/
INSERT INTO wwGlobalPermissions (groupOrUserID,permissionId) VALUES (-2,13)
/
INSERT INTO wwGlobalPermissions (groupOrUserID,permissionId) VALUES (-2,15)
/


create table wwNotification(
  id             number(10)   not null,
  counter        number(10)   not null,
  description    varchar2(64 char) not null,
 constraint pk_wwNotification
        primary key (id)  /* defined as databasekey */ )
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwNotification  allocate extent
/


update wwVersion set versionStr='0.02'
/


