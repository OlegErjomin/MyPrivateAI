--
-- this setting can be changed if neccesary
define overflowTablespace = 'users'
/* Script for database version 035 -  */
/* generated 2026.03.18 14:35 by Oleg Erjomin */
prompt user:
show user
set timing off
spool stop.sql
select 'exit' "--system user" from dual where user like 'SYSTEM%';
spool off
@stop.sql
set timing on


/* wwVersion*/
rename wwVersion to wwVersion_034;
create table wwVersion(
  versionStr     varchar2(10 char) not null,
  dataVersion    number(10)   default 0 not null
)
/


comment on table wwVersion is 'Leo:'
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwVersion  allocate extent
/


insert into wwVersion(versionStr,dataVersion) values('035',0)
/

insert into wwVersion(
  versionStr, dataVersion
  ) select
  versionStr, dataVersion
 from wwVersion_034;


set timing off
spool rename.tql
select 'rename wwVersion_034 to xwwVersion_034;'  "--" from dual
  where not exists(select rownum from wwVersion minus select rownum from wwVersion_034)
  and exists(select * from wwVersion);
spool off
set timing on
@rename.tql



/* wwEntityModel*/
rename wwEntityModel to wwEntityModel_034;
create table wwEntityModel(
  dataSourceId   number(10)   not null,
  data           clob         not null,
  dateSaved      date         not null,
  updatedBy      number(10)   not null,
 constraint pk_wwEntityModel
        primary key (dataSourceId)  /* defined as databasekey */ )
/


comment on table wwEntityModel is 'Leo:'
/


comment on column wwEntityModel.updatedBy IS 'foreign key to wwUsers.userId[nullable]'
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwEntityModel  allocate extent
/

-- [nullable]  / properties 
alter table wwEntityModel add constraint wwEntityModel_1_ref foreign key(updatedBy) references wwUsers(userId);

insert into wwEntityModel(
  dataSourceId, data, dateSaved, updatedBy
  ) select
  dataSourceId, data, dateSaved, updatedBy
 from wwEntityModel_034;


set timing off
spool rename.tql
select 'rename wwEntityModel_034 to xwwEntityModel_034;'  "--" from dual
  where not exists(select rownum from wwEntityModel minus select rownum from wwEntityModel_034)
  and exists(select * from wwEntityModel);
spool off
set timing on
@rename.tql



/* wwUsers*/
rename wwUsers to wwUsers_034;
begin
  execute immediate 'drop index wwUsers_loweredLogin';
exception when others then null;
end;
/
begin
  execute immediate 'drop index wwUsers_displayName';
exception when others then null;
end;
/
begin
  execute immediate 'drop index wwUsers_loweredEmail';
exception when others then null;
end;
/
create table wwUsers(
  userId         number(10)   not null,
  loweredLogin   varchar2(100 char) not null, /*  loginname lowercase  */
  displayName    varchar2(100 char) not null,
  loweredEmail   varchar2(100 char) not null,
  password       varchar2(255 char) not null,
  isActive       number(5)    default 1 not null,
  isLockedOut    number(5)    default 0 not null,
  createDate     date         not null,
  lastLoginDate  date         null,
  lastPasswordChangeDate date         null,
  lastLockoutDate date         null,
  failedPasswordAttemptCount number(10)   default 0 not null,
  timeStampPWReset date         null,
  tokenForPWReset varchar2(100 char),
  lastAccessDate date         null,
  objectGUID     varchar2(36 char) null,
  algorithm      number(10)   default 0 not null,
 constraint pk_wwUsers
        primary key (userId)  /* defined as databasekey */ )
/


comment on column wwUsers.loweredLogin IS ' loginname lowercase '
/


/*  candidate key  */
begin
  execute immediate 'create unique index wwUsers_loweredLogin on wwUsers(loweredLogin)';
exception when others then null;
end;
/
/*  candidate key  */
begin
  execute immediate 'create unique index wwUsers_displayName on wwUsers(displayName)';
exception when others then null;
end;
/
/*  candidate key  */
begin
  execute immediate 'create index wwUsers_loweredEmail on wwUsers(loweredEmail)';
exception when others then null;
end;
/
/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwUsers  allocate extent
/

insert into wwUsers(
  userId, loweredLogin, displayName, loweredEmail, password, isActive, 
  isLockedOut, createDate, lastLoginDate, lastPasswordChangeDate, lastLockoutDate, failedPasswordAttemptCount, 
  timeStampPWReset, tokenForPWReset, lastAccessDate, objectGUID, algorithm
  ) select
  userId, loweredLogin, displayName, loweredEmail, password, isActive, 
  isLockedOut, createDate, lastLoginDate, lastPasswordChangeDate, lastLockoutDate, failedPasswordAttemptCount, 
  timeStampPWReset, tokenForPWReset, lastAccessDate, objectGUID, algorithm
 from wwUsers_034;


set timing off
spool rename.tql
select 'rename wwUsers_034 to xwwUsers_034;'  "--" from dual
  where not exists(select rownum from wwUsers minus select rownum from wwUsers_034)
  and exists(select * from wwUsers);
spool off
set timing on
@rename.tql



/* wwTheme*/
rename wwTheme to wwTheme_034;
begin
  execute immediate 'drop index wwTheme_name';
exception when others then null;
end;
/
create table wwTheme(
  id             number(10)   not null,
  name           varchar2(100 char) not null, /*  systemuniqueue - fixed by making name primary key  */
  data           clob         not null,
  whenUpdated    date         not null,
  updatedBy      number(10)   not null,
 constraint pk_wwTheme
        primary key (id)  /* defined as databasekey */ )
/


comment on column wwTheme.name IS ' systemuniqueue - fixed by making name primary key '
/


comment on column wwTheme.updatedBy IS 'foreign key to wwUsers.userId[nullable]'
/


/*  candidate key  */
begin
  execute immediate 'create unique index wwTheme_name on wwTheme(name)';
exception when others then null;
end;
/
/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwTheme  allocate extent
/

-- [nullable]  / properties 
alter table wwTheme add constraint wwTheme_1_ref foreign key(updatedBy) references wwUsers(userId);

insert into wwTheme(
  id, name, data, whenUpdated, updatedBy
  ) select
  id, name, data, whenUpdated, updatedBy
 from wwTheme_034;


set timing off
spool rename.tql
select 'rename wwTheme_034 to xwwTheme_034;'  "--" from dual
  where not exists(select rownum from wwTheme minus select rownum from wwTheme_034)
  and exists(select * from wwTheme);
spool off
set timing on
@rename.tql



/* wwUserGroups*/
rename wwUserGroups to wwUserGroups_034;
begin
  execute immediate 'drop index wwUserGroups_name';
exception when others then null;
end;
/
create table wwUserGroups(
  id             number(10)   not null,
  owner          number(10)   not null, /* foreign key to wwUsers.userId */
  name           varchar2(100 char) not null,
  description    varchar2(255 char) not null,
 constraint pk_wwUserGroups
        primary key (id)  /* defined as databasekey */ )
/


comment on column wwUserGroups.owner IS 'foreign key to wwUsers.userId'
/


/*  candidate key  */
begin
  execute immediate 'create unique index wwUserGroups_name on wwUserGroups(name)';
exception when others then null;
end;
/
/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwUserGroups  allocate extent
/

alter table wwUserGroups add constraint wwUserGroups_1_ref foreign key(owner) references wwUsers(userId);

insert into wwUserGroups(
  id, owner, name, description
  ) select
  id, owner, name, description
 from wwUserGroups_034;


set timing off
spool rename.tql
select 'rename wwUserGroups_034 to xwwUserGroups_034;'  "--" from dual
  where not exists(select rownum from wwUserGroups minus select rownum from wwUserGroups_034)
  and exists(select * from wwUserGroups);
spool off
set timing on
@rename.tql



/* wwUserGroupMembers*/
rename wwUserGroupMembers to wwUserGroupMembers_034;
create table wwUserGroupMembers(
  groupId        number(10)   not null, /* foreign key to wwUserGroups.id */
  groupOrUserID  number(10)   not null,
 constraint pk_wwUserGroupMembers
        primary key (groupId, groupOrUserID)  /* defined as databasekey */ )
/


comment on column wwUserGroupMembers.groupId IS 'foreign key to wwUserGroups.id'
/


comment on column wwUserGroupMembers.groupOrUserID IS ' what is this '
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwUserGroupMembers  allocate extent
/

alter table wwUserGroupMembers add constraint wwUserGroupMembers_1_ref foreign key(groupId) references wwUserGroups(id);

insert into wwUserGroupMembers(
  groupId, groupOrUserID
  ) select
  groupId, groupOrUserID
 from wwUserGroupMembers_034;


set timing off
spool rename.tql
select 'rename wwUserGroupMembers_034 to xwwUserGroupMembers_034;'  "--" from dual
  where not exists(select rownum from wwUserGroupMembers minus select rownum from wwUserGroupMembers_034)
  and exists(select * from wwUserGroupMembers);
spool off
set timing on
@rename.tql



/* wwDirPermissionsDef*/
rename wwDirPermissionsDef to wwDirPermissionsDef_034;
create table wwDirPermissionsDef(
  id             number(10)   not null,
  description    varchar2(20 char) not null,
 constraint pk_wwDirPermissionsDef
        primary key (id)  /* defined as databasekey */ )
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwDirPermissionsDef  allocate extent
/

insert into wwDirPermissionsDef(
  id, description
  ) select
  id, description
 from wwDirPermissionsDef_034;


set timing off
spool rename.tql
select 'rename wwDirPermissionsDef_034 to xwwDirPermissionsDef_034;'  "--" from dual
  where not exists(select rownum from wwDirPermissionsDef minus select rownum from wwDirPermissionsDef_034)
  and exists(select * from wwDirPermissionsDef);
spool off
set timing on
@rename.tql



/* wwDBTableCounters*/
rename wwDBTableCounters to wwDBTableCounters_034;
create table wwDBTableCounters(
  TableName      varchar2(30 char) not null,
  counter        number(10)   not null,
 constraint pk_wwDBTableCounters
        primary key (TableName)  /* defined as databasekey */ )
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwDBTableCounters  allocate extent
/

insert into wwDBTableCounters(
  TableName, counter
  ) select
  TableName, counter
 from wwDBTableCounters_034;


set timing off
spool rename.tql
select 'rename wwDBTableCounters_034 to xwwDBTableCounters_034;'  "--" from dual
  where not exists(select rownum from wwDBTableCounters minus select rownum from wwDBTableCounters_034)
  and exists(select * from wwDBTableCounters);
spool off
set timing on
@rename.tql



/* wwRoles*/
rename wwRoles to wwRoles_034;
create table wwRoles(
  id             number(10)   not null,
  name           varchar2(100 char) not null,
  permissions    number(10)   not null,
 constraint pk_wwRoles
        primary key (id)  /* defined as databasekey */ )
/


comment on table wwRoles is 'Table for Enum of the Roles'
/


comment on column wwRoles.permissions IS ' ?'
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwRoles  allocate extent
/

insert into wwRoles(
  id, name, permissions
  ) select
  id, name, permissions
 from wwRoles_034;


set timing off
spool rename.tql
select 'rename wwRoles_034 to xwwRoles_034;'  "--" from dual
  where not exists(select rownum from wwRoles minus select rownum from wwRoles_034)
  and exists(select * from wwRoles);
spool off
set timing on
@rename.tql



/* wwDirPermissions*/
rename wwDirPermissions to wwDirPermissions_034;
create table wwDirPermissions(
  userID         number(10)   not null,
  dirID          number(10)   not null,
  permissionsAdded number(10)   not null,
  permissionsDenied number(10)   not null,
 constraint pk_wwDirPermissions
        primary key (userID, dirID)  /* defined as databasekey */ )
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwDirPermissions  allocate extent
/

insert into wwDirPermissions(
  userID, dirID, permissionsAdded, permissionsDenied
  ) select
  userID, dirID, permissionsAdded, permissionsDenied
 from wwDirPermissions_034;


set timing off
spool rename.tql
select 'rename wwDirPermissions_034 to xwwDirPermissions_034;'  "--" from dual
  where not exists(select rownum from wwDirPermissions minus select rownum from wwDirPermissions_034)
  and exists(select * from wwDirPermissions);
spool off
set timing on
@rename.tql



/* wwUserTokenStore*/
rename wwUserTokenStore to wwUserTokenStore_034;
create table wwUserTokenStore(
  userToken      varchar2(22 char) not null,
  lastUsed       date         not null,
  userID         number(10)   not null,
 constraint pk_wwUserTokenStore
        primary key (userToken)  /* defined as databasekey */ )
/


comment on column wwUserTokenStore.userID IS 'foreign key to wwUsers.userId'
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwUserTokenStore  allocate extent
/

alter table wwUserTokenStore add constraint wwUserTokenStore_1_ref foreign key(userID) references wwUsers(userId);

insert into wwUserTokenStore(
  userToken, lastUsed, userID
  ) select
  userToken, lastUsed, userID
 from wwUserTokenStore_034;


set timing off
spool rename.tql
select 'rename wwUserTokenStore_034 to xwwUserTokenStore_034;'  "--" from dual
  where not exists(select rownum from wwUserTokenStore minus select rownum from wwUserTokenStore_034)
  and exists(select * from wwUserTokenStore);
spool off
set timing on
@rename.tql



/* wwStateStorage*/
rename wwStateStorage to wwStateStorage_034;
create table wwStateStorage(
  id             number(10)   not null,
  data           clob         not null,
  dateReferred   date         null,
 constraint pk_wwStateStorage
        primary key (id)  /* defined as databasekey */ )
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwStateStorage  allocate extent
/

insert into wwStateStorage(
  id, data, dateReferred
  ) select
  id, data, dateReferred
 from wwStateStorage_034;


set timing off
spool rename.tql
select 'rename wwStateStorage_034 to xwwStateStorage_034;'  "--" from dual
  where not exists(select rownum from wwStateStorage minus select rownum from wwStateStorage_034)
  and exists(select * from wwStateStorage);
spool off
set timing on
@rename.tql



/* wwDirTree*/
rename wwDirTree to wwDirTree_034;
create table wwDirTree(
  dirID          number(10)   not null,
  name           varchar2(100 char) not null,
  parent         number(10)   not null,
  owner          number(10)   not null,
 constraint pk_wwDirTree
        primary key (dirID)  /* defined as databasekey */ )
/


comment on column wwDirTree.owner IS 'foreign key to wwUsers.userId'
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwDirTree  allocate extent
/

alter table wwDirTree add constraint wwDirTree_1_ref foreign key(owner) references wwUsers(userId);

insert into wwDirTree(
  dirID, name, parent, owner
  ) select
  dirID, name, parent, owner
 from wwDirTree_034;


set timing off
spool rename.tql
select 'rename wwDirTree_034 to xwwDirTree_034;'  "--" from dual
  where not exists(select rownum from wwDirTree minus select rownum from wwDirTree_034)
  and exists(select * from wwDirTree);
spool off
set timing on
@rename.tql



/* wwWorkspaces*/
rename wwWorkspaces to wwWorkspaces_034;
begin
  execute immediate 'drop index wwWorkspaces1';
exception when others then null;
end;
/
create table wwWorkspaces(
  wSID           number(10)   not null,
  dirID          number(10)   not null, /* foreign key to wwDirTree.dirId */
  name           varchar2(100 char) not null,
  data           clob         not null,
  owner          number(10)   not null, /* foreign key to wwUsers.userId */
  dateCreated    date         not null,
  dateUpdated    date         null,
  updatedBy      number(10)   null, /* foreign key to wwUsers.userId[nullable] */
  idguid         varchar2(36 char) not null,
 constraint pk_wwWorkspaces
        primary key (wSID)  /* defined as databasekey */ )
/


comment on column wwWorkspaces.dirID IS 'foreign key to wwDirTree.dirId'
/


comment on column wwWorkspaces.owner IS 'foreign key to wwUsers.userId'
/


comment on column wwWorkspaces.updatedBy IS 'foreign key to wwUsers.userId[nullable]'
/


/*  candidate key  */
begin
  execute immediate 'create unique index wwWorkspaces1 on wwWorkspaces(dirID,name)';
exception when others then null;
end;
/
/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwWorkspaces  allocate extent
/

alter table wwWorkspaces add constraint wwWorkspaces_1_ref foreign key(dirID) references wwDirTree(dirId);
alter table wwWorkspaces add constraint wwWorkspaces_2_ref foreign key(owner) references wwUsers(userId);
-- [nullable]  / properties 
alter table wwWorkspaces add constraint wwWorkspaces_3_ref foreign key(updatedBy) references wwUsers(userId);

insert into wwWorkspaces(
  wSID, dirID, name, data, owner, dateCreated, 
  dateUpdated, updatedBy, idguid
  ) select
  wSID, dirID, name, data, owner, dateCreated, 
  dateUpdated, updatedBy, idguid
 from wwWorkspaces_034;


set timing off
spool rename.tql
select 'rename wwWorkspaces_034 to xwwWorkspaces_034;'  "--" from dual
  where not exists(select rownum from wwWorkspaces minus select rownum from wwWorkspaces_034)
  and exists(select * from wwWorkspaces);
spool off
set timing on
@rename.tql



/* wwWorkSpaceFavorites*/
rename wwWorkSpaceFavorites to wwWorkSpaceFavorites_034;
create table wwWorkSpaceFavorites(
  userID         number(10)   not null, /* foreign key to wwUsers.userId */
  wSID           number(10)   not null, /* foreign key to wwWorkspaces.WSID */
  name           varchar2(100 char) not null,
 constraint pk_wwWorkSpaceFavorites
        primary key (userID, wSID)  /* defined as databasekey */ )
/


comment on column wwWorkSpaceFavorites.userID IS 'foreign key to wwUsers.userId'
/


comment on column wwWorkSpaceFavorites.wSID IS 'foreign key to wwWorkspaces.WSID'
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwWorkSpaceFavorites  allocate extent
/

alter table wwWorkSpaceFavorites add constraint wwWorkSpaceFavorites_1_ref foreign key(userID) references wwUsers(userId);
alter table wwWorkSpaceFavorites add constraint wwWorkSpaceFavorites_2_ref foreign key(wSID) references wwWorkspaces(WSID);

insert into wwWorkSpaceFavorites(
  userID, wSID, name
  ) select
  userID, wSID, name
 from wwWorkSpaceFavorites_034;


set timing off
spool rename.tql
select 'rename wwWorkSpaceFavorites_034 to xwwWorkSpaceFavorites_034;'  "--" from dual
  where not exists(select rownum from wwWorkSpaceFavorites minus select rownum from wwWorkSpaceFavorites_034)
  and exists(select * from wwWorkSpaceFavorites);
spool off
set timing on
@rename.tql



/* wwWorkSpaceHomeDir*/
rename wwWorkSpaceHomeDir to wwWorkSpaceHomeDir_034;
create table wwWorkSpaceHomeDir(
  userID         number(10)   not null, /* foreign key to wwUsers.userId */
  dirID          number(10)   not null,
 constraint pk_wwWorkSpaceHomeDir
        primary key (userID)  /* defined as databasekey */ )
/


comment on column wwWorkSpaceHomeDir.userID IS 'foreign key to wwUsers.userId'
/


comment on column wwWorkSpaceHomeDir.dirID IS 'foreign key to wwDirTree.dirId'
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwWorkSpaceHomeDir  allocate extent
/

alter table wwWorkSpaceHomeDir add constraint wwWorkSpaceHomeDir_1_ref foreign key(userID) references wwUsers(userId);
alter table wwWorkSpaceHomeDir add constraint wwWorkSpaceHomeDir_2_ref foreign key(dirID) references wwDirTree(dirId);

insert into wwWorkSpaceHomeDir(
  userID, dirID
  ) select
  userID, dirID
 from wwWorkSpaceHomeDir_034;


set timing off
spool rename.tql
select 'rename wwWorkSpaceHomeDir_034 to xwwWorkSpaceHomeDir_034;'  "--" from dual
  where not exists(select rownum from wwWorkSpaceHomeDir minus select rownum from wwWorkSpaceHomeDir_034)
  and exists(select * from wwWorkSpaceHomeDir);
spool off
set timing on
@rename.tql



/* wwWorkSpaceRecent*/
rename wwWorkSpaceRecent to wwWorkSpaceRecent_034;
create table wwWorkSpaceRecent(
  userID         number(10)   not null, /* foreign key to wwUsers.userId */
  wSID           number(10)   not null, /* foreign key to wwWorkspaces.WSID */
  timeAccessed   date         not null,
 constraint pk_wwWorkSpaceRecent
        primary key (userID, wSID)  /* defined as databasekey */ )
/


comment on column wwWorkSpaceRecent.userID IS 'foreign key to wwUsers.userId'
/


comment on column wwWorkSpaceRecent.wSID IS 'foreign key to wwWorkspaces.WSID'
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwWorkSpaceRecent  allocate extent
/

alter table wwWorkSpaceRecent add constraint wwWorkSpaceRecent_1_ref foreign key(userID) references wwUsers(userId);
alter table wwWorkSpaceRecent add constraint wwWorkSpaceRecent_2_ref foreign key(wSID) references wwWorkspaces(WSID);

insert into wwWorkSpaceRecent(
  userID, wSID, timeAccessed
  ) select
  userID, wSID, timeAccessed
 from wwWorkSpaceRecent_034;


set timing off
spool rename.tql
select 'rename wwWorkSpaceRecent_034 to xwwWorkSpaceRecent_034;'  "--" from dual
  where not exists(select rownum from wwWorkSpaceRecent minus select rownum from wwWorkSpaceRecent_034)
  and exists(select * from wwWorkSpaceRecent);
spool off
set timing on
@rename.tql



/* wwWidgetTemplates*/
rename wwWidgetTemplates to wwWidgetTemplates_034;
begin
  execute immediate 'drop index wwWidgetTemplates_name';
exception when others then null;
end;
/
create table wwWidgetTemplates(
  wTId           number(10)   not null, /*  START WITH 1000 IGNORED  */
  dirID          number(10)   not null, /* foreign key to wwDirTree.dirId */
  name           varchar2(100 char) not null,
  data           clob         not null,
  owner          number(10)   not null,
 constraint pk_wwWidgetTemplates
        primary key (wTId)  /* defined as databasekey */ )
/


comment on column wwWidgetTemplates.wTId IS ' START WITH 1000 IGNORED '
/


comment on column wwWidgetTemplates.dirID IS 'foreign key to wwDirTree.dirId'
/


comment on column wwWidgetTemplates.owner IS 'foreign key to wwUsers.userId'
/


/*  candidate key  */
begin
  execute immediate 'create unique index wwWidgetTemplates_name on wwWidgetTemplates(dirID,name)';
exception when others then null;
end;
/
/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwWidgetTemplates  allocate extent
/

alter table wwWidgetTemplates add constraint wwWidgetTemplates_1_ref foreign key(dirID) references wwDirTree(dirId);
alter table wwWidgetTemplates add constraint wwWidgetTemplates_2_ref foreign key(owner) references wwUsers(userId);

insert into wwWidgetTemplates(
  wTId, dirID, name, data, owner
  ) select
  wTId, dirID, name, data, owner
 from wwWidgetTemplates_034;


set timing off
spool rename.tql
select 'rename wwWidgetTemplates_034 to xwwWidgetTemplates_034;'  "--" from dual
  where not exists(select rownum from wwWidgetTemplates minus select rownum from wwWidgetTemplates_034)
  and exists(select * from wwWidgetTemplates);
spool off
set timing on
@rename.tql



/* wwImages*/
rename wwImages to wwImages_034;
create table wwImages(
  id             number(10)   not null,
  name           varchar2(255 char) not null,
  prefix         varchar2(1024 char) not null, /*  ?  */
  mime           varchar2(50 char) not null,
  image          blob         not null,
 constraint pk_wwImages
        primary key (id)  /* defined as databasekey */ )
/


comment on column wwImages.prefix IS ' ? '
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwImages  allocate extent
/

insert into wwImages(
  id, name, prefix, mime, image
  ) select
  id, name, prefix, mime, image
 from wwImages_034;


set timing off
spool rename.tql
select 'rename wwImages_034 to xwwImages_034;'  "--" from dual
  where not exists(select rownum from wwImages minus select rownum from wwImages_034)
  and exists(select * from wwImages);
spool off
set timing on
@rename.tql



/* wwAppSettings*/
rename wwAppSettings to wwAppSettings_034;
create table wwAppSettings(
  name           varchar2(100 char) not null,
  JSONValue      clob         not null,
  EnvVarName     varchar2(255 char) null
)
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwAppSettings  allocate extent
/

insert into wwAppSettings(
  name, JSONValue, EnvVarName
  ) select
  name, JSONValue, EnvVarName
 from wwAppSettings_034;


set timing off
spool rename.tql
select 'rename wwAppSettings_034 to xwwAppSettings_034;'  "--" from dual
  where not exists(select rownum from wwAppSettings minus select rownum from wwAppSettings_034)
  and exists(select * from wwAppSettings);
spool off
set timing on
@rename.tql



/* wwAppPermissions*/
rename wwAppPermissions to wwAppPermissions_034;
create table wwAppPermissions(
  groupOrUserID  number(10)   not null,
  permissionId   number(10)   not null,
 constraint pk_wwAppPermissions
        primary key (groupOrUserID, permissionId)  /* defined as databasekey */ )
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwAppPermissions  allocate extent
/

insert into wwAppPermissions(
  groupOrUserID, permissionId
  ) select
  groupOrUserID, permissionId
 from wwAppPermissions_034;


set timing off
spool rename.tql
select 'rename wwAppPermissions_034 to xwwAppPermissions_034;'  "--" from dual
  where not exists(select rownum from wwAppPermissions minus select rownum from wwAppPermissions_034)
  and exists(select * from wwAppPermissions);
spool off
set timing on
@rename.tql



/* wwDataPermissions*/
rename wwDataPermissions to wwDataPermissions_034;
create table wwDataPermissions(
  dataPermissionID number(10)   not null, /* foreign key to wwDataPermissionsDef.id */
  aql            clob         null,
  userID         number(10)   null
)
/


comment on column wwDataPermissions.dataPermissionID IS 'foreign key to wwDataPermissionsDef.id'
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwDataPermissions  allocate extent
/

alter table wwDataPermissions add constraint wwDataPermissions_1_ref foreign key(dataPermissionID) references wwDataPermissionsDef(id);

insert into wwDataPermissions(
  dataPermissionID, aql, userID
  ) select
  dataPermissionID, aql, userID
 from wwDataPermissions_034;


set timing off
spool rename.tql
select 'rename wwDataPermissions_034 to xwwDataPermissions_034;'  "--" from dual
  where not exists(select rownum from wwDataPermissions minus select rownum from wwDataPermissions_034)
  and exists(select * from wwDataPermissions);
spool off
set timing on
@rename.tql



/* wwDataPermissionsDef*/
rename wwDataPermissionsDef to wwDataPermissionsDef_034;
create table wwDataPermissionsDef(
  id             number(10)   not null,
  dataSourceId   number(10)   not null,
  entity         varchar2(100 char) not null,
  title          varchar2(100 char) null,
  dataPermissions number(10)   not null,
  dataFilter     clob         null,
  groupID        number(10)   not null,
 constraint pk_wwDataPermissionsDef
        primary key (id)  /* defined as databasekey */ )
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwDataPermissionsDef  allocate extent
/

insert into wwDataPermissionsDef(
  id, dataSourceId, entity, title, dataPermissions, dataFilter, 
  groupID
  ) select
  id, dataSourceId, entity, title, dataPermissions, dataFilter, 
  groupID
 from wwDataPermissionsDef_034;


set timing off
spool rename.tql
select 'rename wwDataPermissionsDef_034 to xwwDataPermissionsDef_034;'  "--" from dual
  where not exists(select rownum from wwDataPermissionsDef minus select rownum from wwDataPermissionsDef_034)
  and exists(select * from wwDataPermissionsDef);
spool off
set timing on
@rename.tql



/* wwNewDevices*/
rename wwNewDevices to wwNewDevices_034;
create table wwNewDevices(
  Id             number(10)   not null,
  UserID         number(10)   not null,
  Fingerprint    clob         not null,
  Time           date         not null,
  Token          clob         null,
  DeviceName     clob         not null,
  Approved       number(5)    not null
)
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwNewDevices  allocate extent
/

insert into wwNewDevices(
  Id, UserID, Fingerprint, Time, Token, DeviceName, 
  Approved
  ) select
  Id, UserID, Fingerprint, Time, Token, DeviceName, 
  Approved
 from wwNewDevices_034;


set timing off
spool rename.tql
select 'rename wwNewDevices_034 to xwwNewDevices_034;'  "--" from dual
  where not exists(select rownum from wwNewDevices minus select rownum from wwNewDevices_034)
  and exists(select * from wwNewDevices);
spool off
set timing on
@rename.tql



/* wwDataSources*/
rename wwDataSources to wwDataSources_034;
begin
  execute immediate 'drop index wwDataSources_Name';
exception when others then null;
end;
/
create table wwDataSources(
  Id             number(10)   not null,
  Name           varchar2(100 char) not null,
  ConnectionString clob         not null,
  TimeZone       clob         not null,
  analyzeOnStartup number(5)    not null,
  serverType     number(10)   not null,
 constraint pk_wwDataSources
        primary key (Id)  /* defined as databasekey */ )
/



/*  candidate key  */
begin
  execute immediate 'create unique index wwDataSources_Name on wwDataSources(Name)';
exception when others then null;
end;
/
/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwDataSources  allocate extent
/

insert into wwDataSources(
  Id, Name, ConnectionString, TimeZone, analyzeOnStartup, serverType
  ) select
  Id, Name, ConnectionString, TimeZone, analyzeOnStartup, serverType
 from wwDataSources_034;


set timing off
spool rename.tql
select 'rename wwDataSources_034 to xwwDataSources_034;'  "--" from dual
  where not exists(select rownum from wwDataSources minus select rownum from wwDataSources_034)
  and exists(select * from wwDataSources);
spool off
set timing on
@rename.tql



/* wwResource*/
rename wwResource to wwResource_034;
create table wwResource(
  guid           varchar2(40 char) not null,
  dirId          number(10)   not null, /* foreign key to wwDirTree.dirid */
  Name           varchar2(255 char) not null,
  dateUpdated    date         not null,
  MimeType       varchar2(100 char) null,
  Data           blob         null,
  Thumbnail      blob         null,
 constraint pk_wwResource
        primary key (guid)  /* defined as databasekey */ )
/


comment on column wwResource.dirId IS 'foreign key to wwDirTree.dirid'
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwResource  allocate extent
/

alter table wwResource add constraint wwResource_1_ref foreign key(dirId) references wwDirTree(dirid);

insert into wwResource(
  guid, dirId, Name, dateUpdated, MimeType, Data, 
  Thumbnail
  ) select
  guid, dirId, Name, dateUpdated, MimeType, Data, 
  Thumbnail
 from wwResource_034;


set timing off
spool rename.tql
select 'rename wwResource_034 to xwwResource_034;'  "--" from dual
  where not exists(select rownum from wwResource minus select rownum from wwResource_034)
  and exists(select * from wwResource);
spool off
set timing on
@rename.tql



/* wwEntityModelDiagram*/
rename wwEntityModelDiagram to wwEntityModelDiagram_034;
create table wwEntityModelDiagram(
  dataSourceId   number(10)   not null, /* foreign key to wwDataSources.id */
  name           varchar2(1024 char) not null,
  layoutData     clob         not null,
 constraint pk_wwEntityModelDiagram
        primary key (dataSourceId, name)  /* defined as databasekey */ )
/


comment on column wwEntityModelDiagram.dataSourceId IS 'foreign key to wwDataSources.id'
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwEntityModelDiagram  allocate extent
/

alter table wwEntityModelDiagram add constraint wwEntityModelDiagram_1_ref foreign key(dataSourceId) references wwDataSources(id);

insert into wwEntityModelDiagram(
  dataSourceId, name, layoutData
  ) select
  dataSourceId, name, layoutData
 from wwEntityModelDiagram_034;


set timing off
spool rename.tql
select 'rename wwEntityModelDiagram_034 to xwwEntityModelDiagram_034;'  "--" from dual
  where not exists(select rownum from wwEntityModelDiagram minus select rownum from wwEntityModelDiagram_034)
  and exists(select * from wwEntityModelDiagram);
spool off
set timing on
@rename.tql



/* wwWSUsage*/
rename wwWSUsage to wwWSUsage_034;
create table wwWSUsage(
  UserID         number(10)   not null,
  WSID           number(10)   not null,
  Time           date         not null
)
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwWSUsage  allocate extent
/

insert into wwWSUsage(
  UserID, WSID, Time
  ) select
  UserID, WSID, Time
 from wwWSUsage_034;


set timing off
spool rename.tql
select 'rename wwWSUsage_034 to xwwWSUsage_034;'  "--" from dual
  where not exists(select rownum from wwWSUsage minus select rownum from wwWSUsage_034)
  and exists(select * from wwWSUsage);
spool off
set timing on
@rename.tql



/* wwSQLTests*/
rename wwSQLTests to wwSQLTests_034;
create table wwSQLTests(
  Id             number(10)   not null,
  dataSourceId   number(10)   not null,
  AQL            clob         not null,
  SQL            clob         not null,
 constraint pk_wwSQLTests
        primary key (Id)  /* defined as databasekey */ )
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwSQLTests  allocate extent
/

insert into wwSQLTests(
  Id, dataSourceId, AQL, SQL
  ) select
  Id, dataSourceId, AQL, SQL
 from wwSQLTests_034;


set timing off
spool rename.tql
select 'rename wwSQLTests_034 to xwwSQLTests_034;'  "--" from dual
  where not exists(select rownum from wwSQLTests minus select rownum from wwSQLTests_034)
  and exists(select * from wwSQLTests);
spool off
set timing on
@rename.tql



/* wwSQLTestsParmValues*/
rename wwSQLTestsParmValues to wwSQLTestsParmValues_034;
create table wwSQLTestsParmValues(
  Id             number(10)   not null,
  QueryID        number(10)   not null, /* foreign key to wwSQLTests.Id */
  ParamValueList clob         not null,
 constraint pk_wwSQLTestsParmValues
        primary key (Id)  /* defined as databasekey */ )
/


comment on column wwSQLTestsParmValues.QueryID IS 'foreign key to wwSQLTests.Id'
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwSQLTestsParmValues  allocate extent
/

alter table wwSQLTestsParmValues add constraint wwSQLTestsParmValues_1_ref foreign key(QueryID) references wwSQLTests(Id);

insert into wwSQLTestsParmValues(
  Id, QueryID, ParamValueList
  ) select
  Id, QueryID, ParamValueList
 from wwSQLTestsParmValues_034;


set timing off
spool rename.tql
select 'rename wwSQLTestsParmValues_034 to xwwSQLTestsParmValues_034;'  "--" from dual
  where not exists(select rownum from wwSQLTestsParmValues minus select rownum from wwSQLTestsParmValues_034)
  and exists(select * from wwSQLTestsParmValues);
spool off
set timing on
@rename.tql



/* wwStatAQL*/
rename wwStatAQL to wwStatAQL_034;
begin
  execute immediate 'drop index wwStatAQL_Hash';
exception when others then null;
end;
/
create table wwStatAQL(
  Id             number(10)   not null,
  AQL            clob         not null,
  Hash           varchar2(30 char) not null,
 constraint pk_wwStatAQL
        primary key (Id)  /* defined as databasekey */ )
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

insert into wwStatAQL(
  Id, AQL, Hash
  ) select
  Id, AQL, Hash
 from wwStatAQL_034;


set timing off
spool rename.tql
select 'rename wwStatAQL_034 to xwwStatAQL_034;'  "--" from dual
  where not exists(select rownum from wwStatAQL minus select rownum from wwStatAQL_034)
  and exists(select * from wwStatAQL);
spool off
set timing on
@rename.tql



/* wwStatSQL*/
rename wwStatSQL to wwStatSQL_034;
begin
  execute immediate 'drop index wwStatSQL_Hash';
exception when others then null;
end;
/
create table wwStatSQL(
  Id             number(10)   not null,
  SQL            clob         not null,
  Hash           varchar2(30 char) not null,
 constraint pk_wwStatSQL
        primary key (Id)  /* defined as databasekey */ )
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

insert into wwStatSQL(
  Id, SQL, Hash
  ) select
  Id, SQL, Hash
 from wwStatSQL_034;


set timing off
spool rename.tql
select 'rename wwStatSQL_034 to xwwStatSQL_034;'  "--" from dual
  where not exists(select rownum from wwStatSQL minus select rownum from wwStatSQL_034)
  and exists(select * from wwStatSQL);
spool off
set timing on
@rename.tql



/* wwStatParams*/
rename wwStatParams to wwStatParams_034;
begin
  execute immediate 'drop index wwStatParams_Hash';
exception when others then null;
end;
/
create table wwStatParams(
  Id             number(10)   not null,
  Params         clob         not null,
  Hash           varchar2(30 char) not null,
 constraint pk_wwStatParams
        primary key (Id)  /* defined as databasekey */ )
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

insert into wwStatParams(
  Id, Params, Hash
  ) select
  Id, Params, Hash
 from wwStatParams_034;


set timing off
spool rename.tql
select 'rename wwStatParams_034 to xwwStatParams_034;'  "--" from dual
  where not exists(select rownum from wwStatParams minus select rownum from wwStatParams_034)
  and exists(select * from wwStatParams);
spool off
set timing on
@rename.tql



/* wwStatistics*/
rename wwStatistics to wwStatistics_034;
create table wwStatistics(
  ID             number(10)   not null,
  AQLID          number(10)   not null, /* foreign key to wwStatAQL.Id */
  SQLID          number(10)   not null, /* foreign key to wwStatSQL.Id */
  ParamID        number(10)   not null, /* foreign key to wwStatParams.Id */
  DataSourceID   number(10)   not null,
  UserID         number(10)   not null, /* foreign key to wwUsers.userId */
  WSID           number(10)   not null,
  WidgetID       number(10)   not null,
  startCall      date         not null,
  queryTime      number(10)   not null,
  succeeded      number(5)    not null,
 constraint pk_wwStatistics
        primary key (ID)  /* defined as databasekey */ )
/


comment on column wwStatistics.AQLID IS 'foreign key to wwStatAQL.Id'
/


comment on column wwStatistics.SQLID IS 'foreign key to wwStatSQL.Id'
/


comment on column wwStatistics.ParamID IS 'foreign key to wwStatParams.Id'
/


comment on column wwStatistics.UserID IS 'foreign key to wwUsers.userId'
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwStatistics  allocate extent
/

alter table wwStatistics add constraint wwStatistics_1_ref foreign key(AQLID) references wwStatAQL(Id);
alter table wwStatistics add constraint wwStatistics_2_ref foreign key(SQLID) references wwStatSQL(Id);
alter table wwStatistics add constraint wwStatistics_3_ref foreign key(ParamID) references wwStatParams(Id);
alter table wwStatistics add constraint wwStatistics_4_ref foreign key(UserID) references wwUsers(userId);

insert into wwStatistics(
  ID, AQLID, SQLID, ParamID, DataSourceID, UserID, 
  WSID, WidgetID, startCall, queryTime, succeeded
  ) select
  ID, AQLID, SQLID, ParamID, DataSourceID, UserID, 
  WSID, WidgetID, startCall, queryTime, succeeded
 from wwStatistics_034;


set timing off
spool rename.tql
select 'rename wwStatistics_034 to xwwStatistics_034;'  "--" from dual
  where not exists(select rownum from wwStatistics minus select rownum from wwStatistics_034)
  and exists(select * from wwStatistics);
spool off
set timing on
@rename.tql



/* wwStatErrors*/
rename wwStatErrors to wwStatErrors_034;
create table wwStatErrors(
  Id             number(10)   not null,
  QueryID        number(10)   not null,
  Error          varchar2(1024 char) not null,
 constraint pk_wwStatErrors
        primary key (Id)  /* defined as databasekey */ )
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwStatErrors  allocate extent
/

insert into wwStatErrors(
  Id, QueryID, Error
  ) select
  Id, QueryID, Error
 from wwStatErrors_034;


set timing off
spool rename.tql
select 'rename wwStatErrors_034 to xwwStatErrors_034;'  "--" from dual
  where not exists(select rownum from wwStatErrors minus select rownum from wwStatErrors_034)
  and exists(select * from wwStatErrors);
spool off
set timing on
@rename.tql



/* wwExport*/
rename wwExport to wwExport_034;
create table wwExport(
  Id             number(10)   not null,
  Name           varchar2(1024 char) not null,
  ExportContent  clob         not null,
  whenUpdated    date         not null,
 constraint pk_wwExport
        primary key (Id)  /* defined as databasekey */ )
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwExport  allocate extent
/

insert into wwExport(
  Id, Name, ExportContent, whenUpdated
  ) select
  Id, Name, ExportContent, whenUpdated
 from wwExport_034;


set timing off
spool rename.tql
select 'rename wwExport_034 to xwwExport_034;'  "--" from dual
  where not exists(select rownum from wwExport minus select rownum from wwExport_034)
  and exists(select * from wwExport);
spool off
set timing on
@rename.tql



/* wwSessionStore*/
rename wwSessionStore to wwSessionStore_034;
create table wwSessionStore(
  SessionId      number(10)   not null,
  userId         number(10)   not null, /* foreign key to wwUsers.userId */
  authSourceType number(10)   not null,
  authSourceId   varchar2(255 char),
  samlSessionIndex varchar2(50 char),
  samlSubject    varchar2(255 char),
  oidTokens      varchar2(4000 char),
  refreshToken   varchar2(64 char) not null,
  prevRefreshToken varchar2(64 char),
  issuedAt       date         not null,
  lastUsedAt     date         not null,
  expiresAt      date         not null,
  idleExpiresAt  date         not null,
  prevExpiresAt  date         not null,
 constraint pk_wwSessionStore
        primary key (SessionId)  /* defined as databasekey */ )
/


comment on column wwSessionStore.userId IS 'foreign key to wwUsers.userId'
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwSessionStore  allocate extent
/

alter table wwSessionStore add constraint wwSessionStore_1_ref foreign key(userId) references wwUsers(userId);

insert into wwSessionStore(
  SessionId, userId, authSourceType, authSourceId, samlSessionIndex, samlSubject, 
  oidTokens, refreshToken, prevRefreshToken, issuedAt, lastUsedAt, expiresAt, 
  idleExpiresAt, prevExpiresAt
  ) select
  SessionId, userId, authSourceType, authSourceId, samlSessionIndex, samlSubject, 
  oidTokens, refreshToken, prevRefreshToken, issuedAt, lastUsedAt, expiresAt, 
  idleExpiresAt, prevExpiresAt
 from wwSessionStore_034;


set timing off
spool rename.tql
select 'rename wwSessionStore_034 to xwwSessionStore_034;'  "--" from dual
  where not exists(select rownum from wwSessionStore minus select rownum from wwSessionStore_034)
  and exists(select * from wwSessionStore);
spool off
set timing on
@rename.tql



------------------------------------------------------------
-- COLUMN DEFAULT AND NULL
------------------------------------------------------------


------------------------------------------------------------
-- TABLES
------------------------------------------------------------

------------------------------------------------------------
-- SYSTEMTABLES
------------------------------------------------------------

-- wwVersion
alter table wwVersion modify dataVersion default 0;
begin
  execute immediate 'alter table wwVersion modify dataVersion NOT NULL';
exception when others then null;
end;
/



-- wwEntityModel
alter table wwEntityModel modify updatedBy default NULL;
begin
  execute immediate 'alter table wwEntityModel modify updatedBy NOT NULL';
exception when others then null;
end;
/



-- wwUsers
alter table wwUsers modify isActive default 1;
begin
  execute immediate 'alter table wwUsers modify isActive NOT NULL';
exception when others then null;
end;
/

alter table wwUsers modify isLockedOut default 0;
begin
  execute immediate 'alter table wwUsers modify isLockedOut NOT NULL';
exception when others then null;
end;
/

alter table wwUsers modify failedPasswordAttemptCount default 0;
begin
  execute immediate 'alter table wwUsers modify failedPasswordAttemptCount NOT NULL';
exception when others then null;
end;
/

alter table wwUsers modify algorithm default 0;
begin
  execute immediate 'alter table wwUsers modify algorithm NOT NULL';
exception when others then null;
end;
/



-- wwTheme
alter table wwTheme modify updatedBy default NULL;
begin
  execute immediate 'alter table wwTheme modify updatedBy NOT NULL';
exception when others then null;
end;
/



-- wwUserGroups
alter table wwUserGroups modify owner default NULL;
begin
  execute immediate 'alter table wwUserGroups modify owner NOT NULL';
exception when others then null;
end;
/



-- wwUserGroupMembers
alter table wwUserGroupMembers modify groupId default NULL;
begin
  execute immediate 'alter table wwUserGroupMembers modify groupId NOT NULL';
exception when others then null;
end;
/



-- wwDirPermissionsDef


-- wwDBTableCounters


-- wwRoles


-- wwDirPermissions


-- wwUserTokenStore
alter table wwUserTokenStore modify userID default NULL;
begin
  execute immediate 'alter table wwUserTokenStore modify userID NOT NULL';
exception when others then null;
end;
/



-- wwStateStorage


-- wwDirTree
alter table wwDirTree modify owner default NULL;
begin
  execute immediate 'alter table wwDirTree modify owner NOT NULL';
exception when others then null;
end;
/



-- wwWorkspaces
alter table wwWorkspaces modify dirID default NULL;
begin
  execute immediate 'alter table wwWorkspaces modify dirID NOT NULL';
exception when others then null;
end;
/

alter table wwWorkspaces modify owner default NULL;
begin
  execute immediate 'alter table wwWorkspaces modify owner NOT NULL';
exception when others then null;
end;
/

alter table wwWorkspaces modify updatedBy default NULL;
begin
  execute immediate 'alter table wwWorkspaces modify updatedBy NULL';
exception when others then null;
end;
/



-- wwWorkSpaceFavorites
alter table wwWorkSpaceFavorites modify userID default NULL;
begin
  execute immediate 'alter table wwWorkSpaceFavorites modify userID NOT NULL';
exception when others then null;
end;
/

alter table wwWorkSpaceFavorites modify wSID default NULL;
begin
  execute immediate 'alter table wwWorkSpaceFavorites modify wSID NOT NULL';
exception when others then null;
end;
/



-- wwWorkSpaceHomeDir
alter table wwWorkSpaceHomeDir modify userID default NULL;
begin
  execute immediate 'alter table wwWorkSpaceHomeDir modify userID NOT NULL';
exception when others then null;
end;
/

alter table wwWorkSpaceHomeDir modify dirID default NULL;
begin
  execute immediate 'alter table wwWorkSpaceHomeDir modify dirID NOT NULL';
exception when others then null;
end;
/



-- wwWorkSpaceRecent
alter table wwWorkSpaceRecent modify userID default NULL;
begin
  execute immediate 'alter table wwWorkSpaceRecent modify userID NOT NULL';
exception when others then null;
end;
/

alter table wwWorkSpaceRecent modify wSID default NULL;
begin
  execute immediate 'alter table wwWorkSpaceRecent modify wSID NOT NULL';
exception when others then null;
end;
/



-- wwWidgetTemplates
alter table wwWidgetTemplates modify dirID default NULL;
begin
  execute immediate 'alter table wwWidgetTemplates modify dirID NOT NULL';
exception when others then null;
end;
/

alter table wwWidgetTemplates modify owner default NULL;
begin
  execute immediate 'alter table wwWidgetTemplates modify owner NOT NULL';
exception when others then null;
end;
/



-- wwImages


-- wwAppSettings


-- wwAppPermissions


-- wwDataPermissions
alter table wwDataPermissions modify dataPermissionID default NULL;
begin
  execute immediate 'alter table wwDataPermissions modify dataPermissionID NOT NULL';
exception when others then null;
end;
/



-- wwDataPermissionsDef


-- wwNewDevices


-- wwDataSources


-- wwResource
alter table wwResource modify dirId default NULL;
begin
  execute immediate 'alter table wwResource modify dirId NOT NULL';
exception when others then null;
end;
/



-- wwEntityModelDiagram
alter table wwEntityModelDiagram modify dataSourceId default NULL;
begin
  execute immediate 'alter table wwEntityModelDiagram modify dataSourceId NOT NULL';
exception when others then null;
end;
/



-- wwWSUsage


-- wwSQLTests


-- wwSQLTestsParmValues
alter table wwSQLTestsParmValues modify QueryID default NULL;
begin
  execute immediate 'alter table wwSQLTestsParmValues modify QueryID NOT NULL';
exception when others then null;
end;
/



-- wwStatAQL


-- wwStatSQL


-- wwStatParams


-- wwStatistics
alter table wwStatistics modify AQLID default NULL;
begin
  execute immediate 'alter table wwStatistics modify AQLID NOT NULL';
exception when others then null;
end;
/

alter table wwStatistics modify SQLID default NULL;
begin
  execute immediate 'alter table wwStatistics modify SQLID NOT NULL';
exception when others then null;
end;
/

alter table wwStatistics modify ParamID default NULL;
begin
  execute immediate 'alter table wwStatistics modify ParamID NOT NULL';
exception when others then null;
end;
/

alter table wwStatistics modify UserID default NULL;
begin
  execute immediate 'alter table wwStatistics modify UserID NOT NULL';
exception when others then null;
end;
/



-- wwStatErrors


-- wwExport


-- wwSessionStore
alter table wwSessionStore modify userId default NULL;
begin
  execute immediate 'alter table wwSessionStore modify userId NOT NULL';
exception when others then null;
end;
/



------------------------------------------------------------
-- INDEX ORGANIZED TABLES
------------------------------------------------------------
