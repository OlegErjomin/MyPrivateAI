/* Script for database version 035 -  */
/* generated 2026.03.18 15:18 by Alexander Gostintsev */
SET ANSI_PADDING OFF; /* to prevent MSSQLServer from appending spaces to columns */

/* sysversion table exists allready */

/* System tables is created here. */


if not exists (select * from dbo.sysobjects where id = object_id('wwAppPermissions'))
create table wwAppPermissions(
  groupOrUserID  int          not null,
  permissionId   int          not null,
 constraint pk_wwAppPermissions
        primary key (groupOrUserID, permissionId)  /* defined as databasekey */ );




if not exists (select * from dbo.sysobjects where id = object_id('wwAppSettings'))
create table wwAppSettings(
  name           nvarchar(100) not null,
  JSONValue      nvarchar(max) not null,
  EnvVarName     nvarchar(255) null
);




if not exists (select * from dbo.sysobjects where id = object_id('wwDBTableCounters'))
create table wwDBTableCounters(
  TableName      nvarchar(30) not null,
  counter        int          not null,
 constraint pk_wwDBTableCounters
        primary key (TableName)  /* defined as databasekey */ );




if not exists (select * from dbo.sysobjects where id = object_id('wwDataPermissions'))
create table wwDataPermissions(
  dataPermissionID int          not null, /* foreign key to wwDataPermissionsDef.id */
  aql            nvarchar(max) null,
  userID         int          null
);

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwDataPermissions') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwDataPermissions') and name ='dataPermissionID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwDataPermissions','column','dataPermissionID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDataPermissionsDef.id', 'user', dbo, 'table', 'wwDataPermissions','column','dataPermissionID'



if not exists (select * from dbo.sysobjects where id = object_id('wwDataPermissionsDef'))
create table wwDataPermissionsDef(
  id             int          identity(1,1)  not null,
  dataSourceId   int          not null,
  entity         nvarchar(100) not null,
  title          nvarchar(100) null,
  dataPermissions int          not null,
  dataFilter     nvarchar(max) null,
  groupID        int          not null,
 constraint pk_wwDataPermissionsDef
        primary key (id)  /* defined as databasekey */ );




if not exists (select * from dbo.sysobjects where id = object_id('wwDataSources'))
create table wwDataSources(
  Id             int          identity(1,1)  not null,
  Name           nvarchar(100) not null,
  ConnectionString nvarchar(max) not null,
  TimeZone       nvarchar(max) not null,
  analyzeOnStartup numeric(5,0) not null,
  serverType     int          not null,
 constraint pk_wwDataSources
        primary key (Id)  /* defined as databasekey */ );


/*  candidate key  */
if not exists (select * from dbo.sysindexes where name = 'wwDataSources_Name'  and id = object_id('wwDataSources'))
if exists (select * from dbo.sysobjects where id =  object_id('wwDataSources')) -- test that table exists
create unique index wwDataSources_Name on wwDataSources(Name);



if not exists (select * from dbo.sysobjects where id = object_id('wwDirPermissions'))
create table wwDirPermissions(
  userID         int          not null,
  dirID          int          not null,
  permissionsAdded int          not null,
  permissionsDenied int          not null,
 constraint pk_wwDirPermissions
        primary key (userID, dirID)  /* defined as databasekey */ );




if not exists (select * from dbo.sysobjects where id = object_id('wwDirPermissionsDef'))
create table wwDirPermissionsDef(
  id             int          not null,
  description    nvarchar(20) not null,
 constraint pk_wwDirPermissionsDef
        primary key (id)  /* defined as databasekey */ );




if not exists (select * from dbo.sysobjects where id = object_id('wwDirTree'))
create table wwDirTree(
  dirID          int          identity(1,1)  not null,
  name           nvarchar(100) not null,
  parent         int          not null,
  owner          int          not null,
 constraint pk_wwDirTree
        primary key (dirID)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwDirTree') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwDirTree') and name ='owner'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwDirTree','column','owner'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwDirTree','column','owner'



if not exists (select * from dbo.sysobjects where id = object_id('wwEntityModel'))
create table wwEntityModel(
  dataSourceId   int          not null,
  data           nvarchar(max) not null,
  dateSaved      datetime     not null,
  updatedBy      int          not null,
 constraint pk_wwEntityModel
        primary key (dataSourceId)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwEntityModel') and minor_id=0)
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwEntityModel'

execute sp_addextendedproperty 'MS_Description', 'Leo:', 'user', dbo, 'table', 'wwEntityModel'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwEntityModel') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwEntityModel') and name ='updatedBy'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwEntityModel','column','updatedBy'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId[nullable]', 'user', dbo, 'table', 'wwEntityModel','column','updatedBy'



if not exists (select * from dbo.sysobjects where id = object_id('wwEntityModelDiagram'))
create table wwEntityModelDiagram(
  dataSourceId   int          not null, /* foreign key to wwDataSources.id */
  name           nvarchar(1024) not null,
  layoutData     nvarchar(max) not null,
 constraint pk_wwEntityModelDiagram
        primary key (dataSourceId, name)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwEntityModelDiagram') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwEntityModelDiagram') and name ='dataSourceId'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwEntityModelDiagram','column','dataSourceId'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDataSources.id', 'user', dbo, 'table', 'wwEntityModelDiagram','column','dataSourceId'



if not exists (select * from dbo.sysobjects where id = object_id('wwExport'))
create table wwExport(
  Id             int          identity(1,1)  not null,
  Name           nvarchar(1024) not null,
  ExportContent  nvarchar(max) not null,
  whenUpdated    datetime     not null,
 constraint pk_wwExport
        primary key (Id)  /* defined as databasekey */ );




if not exists (select * from dbo.sysobjects where id = object_id('wwImages'))
create table wwImages(
  id             int          identity(1,1)  not null,
  name           nvarchar(255) not null,
  prefix         nvarchar(1024) not null, /*  ?  */
  mime           nvarchar(50) not null,
  image          varbinary(max) not null,
 constraint pk_wwImages
        primary key (id)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwImages') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwImages') and name ='prefix'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwImages','column','prefix'

execute sp_addextendedproperty 'MS_Description', '?', 'user', dbo, 'table', 'wwImages','column','prefix'



if not exists (select * from dbo.sysobjects where id = object_id('wwNewDevices'))
create table wwNewDevices(
  Id             int          identity(1,1)  not null,
  UserID         int          not null,
  Fingerprint    nvarchar(max) not null,
  Time           datetime     not null,
  Token          nvarchar(max) null,
  DeviceName     nvarchar(max) not null,
  Approved       bit not null
);




if not exists (select * from dbo.sysobjects where id = object_id('wwResource'))
create table wwResource(
  guid           nvarchar(40) not null,
  dirId          int          not null, /* foreign key to wwDirTree.dirid */
  Name           nvarchar(255) not null,
  dateUpdated    datetime     not null,
  MimeType       nvarchar(100) null,
  Data           varbinary(max) null,
  Thumbnail      varbinary(max) null,
 constraint pk_wwResource
        primary key (guid)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwResource') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwResource') and name ='dirId'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwResource','column','dirId'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDirTree.dirid', 'user', dbo, 'table', 'wwResource','column','dirId'



if not exists (select * from dbo.sysobjects where id = object_id('wwRoles'))
create table wwRoles(
  id             int          not null,
  name           nvarchar(100) not null,
  permissions    int          not null,
 constraint pk_wwRoles
        primary key (id)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwRoles') and minor_id=0)
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwRoles'

execute sp_addextendedproperty 'MS_Description', 'Table for Enum of the Roles', 'user', dbo, 'table', 'wwRoles'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwRoles') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwRoles') and name ='permissions'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwRoles','column','permissions'

execute sp_addextendedproperty 'MS_Description', '?', 'user', dbo, 'table', 'wwRoles','column','permissions'



if not exists (select * from dbo.sysobjects where id = object_id('wwSQLTests'))
create table wwSQLTests(
  Id             int          identity(1,1)  not null,
  dataSourceId   int          not null,
  AQL            nvarchar(max) not null,
  SQL            nvarchar(max) not null,
 constraint pk_wwSQLTests
        primary key (Id)  /* defined as databasekey */ );




if not exists (select * from dbo.sysobjects where id = object_id('wwSQLTestsParmValues'))
create table wwSQLTestsParmValues(
  Id             int          identity(1,1)  not null,
  QueryID        int          not null, /* foreign key to wwSQLTests.Id */
  ParamValueList nvarchar(max) not null,
 constraint pk_wwSQLTestsParmValues
        primary key (Id)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwSQLTestsParmValues') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwSQLTestsParmValues') and name ='QueryID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwSQLTestsParmValues','column','QueryID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwSQLTests.Id', 'user', dbo, 'table', 'wwSQLTestsParmValues','column','QueryID'



if not exists (select * from dbo.sysobjects where id = object_id('wwSessionStore'))
create table wwSessionStore(
  SessionId      int          identity(1,1)  not null,
  userId         int          not null, /* foreign key to wwUsers.userId */
  authSourceType int          not null,
  authSourceId   nvarchar(255),
  samlSessionIndex nvarchar(50),
  samlSubject    nvarchar(255),
  oidTokens      nvarchar(4000),
  refreshToken   nvarchar(64) not null,
  prevRefreshToken nvarchar(64),
  issuedAt       datetime     not null,
  lastUsedAt     datetime     not null,
  expiresAt      datetime     not null,
  idleExpiresAt  datetime     not null,
  prevExpiresAt  datetime     null,
 constraint pk_wwSessionStore
        primary key (SessionId)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwSessionStore') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwSessionStore') and name ='userId'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwSessionStore','column','userId'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwSessionStore','column','userId'



if not exists (select * from dbo.sysobjects where id = object_id('wwStatAQL'))
create table wwStatAQL(
  Id             int          identity(1,1)  not null,
  AQL            nvarchar(max) not null,
  Hash           nvarchar(30) not null,
 constraint pk_wwStatAQL
        primary key (Id)  /* defined as databasekey */ );


/*  candidate key  */
if not exists (select * from dbo.sysindexes where name = 'wwStatAQL_Hash'  and id = object_id('wwStatAQL'))
if exists (select * from dbo.sysobjects where id =  object_id('wwStatAQL')) -- test that table exists
create unique index wwStatAQL_Hash on wwStatAQL(Hash);



if not exists (select * from dbo.sysobjects where id = object_id('wwStatErrors'))
create table wwStatErrors(
  Id             int          identity(1,1)  not null,
  QueryID        int          not null,
  Error          nvarchar(1024) not null,
 constraint pk_wwStatErrors
        primary key (Id)  /* defined as databasekey */ );




if not exists (select * from dbo.sysobjects where id = object_id('wwStatParams'))
create table wwStatParams(
  Id             int          identity(1,1)  not null,
  Params         nvarchar(max) not null,
  Hash           nvarchar(30) not null,
 constraint pk_wwStatParams
        primary key (Id)  /* defined as databasekey */ );


/*  candidate key  */
if not exists (select * from dbo.sysindexes where name = 'wwStatParams_Hash'  and id = object_id('wwStatParams'))
if exists (select * from dbo.sysobjects where id =  object_id('wwStatParams')) -- test that table exists
create unique index wwStatParams_Hash on wwStatParams(Hash);



if not exists (select * from dbo.sysobjects where id = object_id('wwStatSQL'))
create table wwStatSQL(
  Id             int          identity(1,1)  not null,
  SQL            nvarchar(max) not null,
  Hash           nvarchar(30) not null,
 constraint pk_wwStatSQL
        primary key (Id)  /* defined as databasekey */ );


/*  candidate key  */
if not exists (select * from dbo.sysindexes where name = 'wwStatSQL_Hash'  and id = object_id('wwStatSQL'))
if exists (select * from dbo.sysobjects where id =  object_id('wwStatSQL')) -- test that table exists
create unique index wwStatSQL_Hash on wwStatSQL(Hash);



if not exists (select * from dbo.sysobjects where id = object_id('wwStateStorage'))
create table wwStateStorage(
  id             int          identity(1,1)  not null,
  data           nvarchar(max) not null,
  dateReferred   datetime     null,
 constraint pk_wwStateStorage
        primary key (id)  /* defined as databasekey */ );




if not exists (select * from dbo.sysobjects where id = object_id('wwStatistics'))
create table wwStatistics(
  ID             int          identity(1,1)  not null,
  AQLID          int          not null, /* foreign key to wwStatAQL.Id */
  SQLID          int          not null, /* foreign key to wwStatSQL.Id */
  ParamID        int          not null, /* foreign key to wwStatParams.Id */
  DataSourceID   int          not null,
  UserID         int          not null, /* foreign key to wwUsers.userId */
  WSID           int          not null,
  WidgetID       bigint       not null,
  startCall      datetime     not null,
  queryTime      float        not null,
  succeeded      bit          not null,
 constraint pk_wwStatistics
        primary key (ID)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwStatistics') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwStatistics') and name ='AQLID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwStatistics','column','AQLID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwStatAQL.Id', 'user', dbo, 'table', 'wwStatistics','column','AQLID'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwStatistics') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwStatistics') and name ='SQLID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwStatistics','column','SQLID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwStatSQL.Id', 'user', dbo, 'table', 'wwStatistics','column','SQLID'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwStatistics') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwStatistics') and name ='ParamID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwStatistics','column','ParamID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwStatParams.Id', 'user', dbo, 'table', 'wwStatistics','column','ParamID'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwStatistics') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwStatistics') and name ='UserID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwStatistics','column','UserID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwStatistics','column','UserID'

if not exists (select * from dbo.sysindexes where name = 'IX_wwStatistics')
CREATE NONCLUSTERED INDEX [IX_wwStatistics] ON [dbo].[wwStatistics]([startCall] ASC) INCLUDE([succeeded],[DataSourceID],[UserID],[SQLID]);

if not exists (select * from dbo.sysobjects where id = object_id('wwTheme'))
create table wwTheme(
  id             int          identity(1,1)  not null,
  name           nvarchar(100) not null, /*  systemuniqueue - fixed by making name primary key  */
  data           nvarchar(max) not null,
  whenUpdated    datetime     not null,
  updatedBy      int          not null,
 constraint pk_wwTheme
        primary key (id)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwTheme') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwTheme') and name ='name'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwTheme','column','name'

execute sp_addextendedproperty 'MS_Description', 'systemuniqueue - fixed by making name primary key', 'user', dbo, 'table', 'wwTheme','column','name'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwTheme') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwTheme') and name ='updatedBy'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwTheme','column','updatedBy'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId[nullable]', 'user', dbo, 'table', 'wwTheme','column','updatedBy'

/*  candidate key  */
if not exists (select * from dbo.sysindexes where name = 'wwTheme_name'  and id = object_id('wwTheme'))
if exists (select * from dbo.sysobjects where id =  object_id('wwTheme')) -- test that table exists
create unique index wwTheme_name on wwTheme(name);



if not exists (select * from dbo.sysobjects where id = object_id('wwUserGroupMembers'))
create table wwUserGroupMembers(
  groupId        int          not null, /* foreign key to wwUserGroups.id */
  groupOrUserID  int          not null,
 constraint pk_wwUserGroupMembers
        primary key (groupId, groupOrUserID)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwUserGroupMembers') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwUserGroupMembers') and name ='groupId'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwUserGroupMembers','column','groupId'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUserGroups.id', 'user', dbo, 'table', 'wwUserGroupMembers','column','groupId'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwUserGroupMembers') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwUserGroupMembers') and name ='groupOrUserID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwUserGroupMembers','column','groupOrUserID'

execute sp_addextendedproperty 'MS_Description', 'what is this', 'user', dbo, 'table', 'wwUserGroupMembers','column','groupOrUserID'



if not exists (select * from dbo.sysobjects where id = object_id('wwUserGroups'))
create table wwUserGroups(
  id             int          identity(1,1)  not null,
  owner          int          not null, /* foreign key to wwUsers.userId */
  name           nvarchar(100) not null,
  description    nvarchar(255) not null,
 constraint pk_wwUserGroups
        primary key (id)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwUserGroups') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwUserGroups') and name ='owner'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwUserGroups','column','owner'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwUserGroups','column','owner'

/*  candidate key  */
if not exists (select * from dbo.sysindexes where name = 'wwUserGroups_name'  and id = object_id('wwUserGroups'))
if exists (select * from dbo.sysobjects where id =  object_id('wwUserGroups')) -- test that table exists
create unique index wwUserGroups_name on wwUserGroups(name);



if not exists (select * from dbo.sysobjects where id = object_id('wwUserTokenStore'))
create table wwUserTokenStore(
  userToken      nvarchar(22) not null,
  lastUsed       datetime     not null,
  userID         int          not null,
 constraint pk_wwUserTokenStore
        primary key (userToken)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwUserTokenStore') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwUserTokenStore') and name ='userID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwUserTokenStore','column','userID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwUserTokenStore','column','userID'



if not exists (select * from dbo.sysobjects where id = object_id('wwUsers'))
create table wwUsers(
  userId         int          identity(1,1)  not null,
  loweredLogin   nvarchar(100) not null, /*  loginname lowercase  */
  displayName    nvarchar(100) not null,
  loweredEmail   nvarchar(100) not null,
  password       nvarchar(255) not null,
  isActive       numeric(5,0) constraint wwUsers_isActive_default default 1 not null,
  isLockedOut    numeric(5,0) constraint wwUsers_isLockedOut_default default 0 not null,
  createDate     datetime     not null,
  lastLoginDate  datetime     null,
  lastPasswordChangeDate datetime     null,
  lastLockoutDate datetime     null,
  failedPasswordAttemptCount int          constraint wwUsers_failedPasswordAttemptCount_default default 0 not null,
  timeStampPWReset datetime     null,
  tokenForPWReset nvarchar(100),
  lastAccessDate datetime     null,
  objectGUID     nvarchar(36) null,
  algorithm      int          constraint wwUsers_algorithm_default default 0 not null,
 constraint pk_wwUsers
        primary key (userId)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwUsers') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwUsers') and name ='loweredLogin'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwUsers','column','loweredLogin'

execute sp_addextendedproperty 'MS_Description', 'loginname lowercase', 'user', dbo, 'table', 'wwUsers','column','loweredLogin'

/*  candidate key  */
if not exists (select * from dbo.sysindexes where name = 'wwUsers_loweredLogin'  and id = object_id('wwUsers'))
if exists (select * from dbo.sysobjects where id =  object_id('wwUsers')) -- test that table exists
create unique index wwUsers_loweredLogin on wwUsers(loweredLogin);

/*  candidate key  */
if not exists (select * from dbo.sysindexes where name = 'wwUsers_displayName'  and id = object_id('wwUsers'))
if exists (select * from dbo.sysobjects where id =  object_id('wwUsers')) -- test that table exists
create unique index wwUsers_displayName on wwUsers(displayName);

/*  candidate key  */
if not exists (select * from dbo.sysindexes where name = 'wwUsers_loweredEmail'  and id = object_id('wwUsers'))
if exists (select * from dbo.sysobjects where id =  object_id('wwUsers')) -- test that table exists
create index wwUsers_loweredEmail on wwUsers(loweredEmail);



if not exists (select * from dbo.sysobjects where id = object_id('wwVersion'))
create table wwVersion(
  versionStr     nvarchar(10) not null,
  dataVersion    int          constraint wwVersion_dataVersion_default default 0 not null
);

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwVersion') and minor_id=0)
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwVersion'

execute sp_addextendedproperty 'MS_Description', 'Leo:', 'user', dbo, 'table', 'wwVersion'



insert into wwVersion(versionStr,dataVersion) values('035',0);


if not exists (select * from dbo.sysobjects where id = object_id('wwWSUsage'))
create table wwWSUsage(
  UserID         int          not null,
  WSID           int          not null,
  Time           datetime     not null
);




if not exists (select * from dbo.sysobjects where id = object_id('wwWidgetTemplates'))
create table wwWidgetTemplates(
  wTId           int          identity(1,1)  not null, /*  START WITH 1000 IGNORED  */
  dirID          int          not null, /* foreign key to wwDirTree.dirId */
  name           nvarchar(100) not null,
  data           nvarchar(max) not null,
  owner          int          not null,
 constraint pk_wwWidgetTemplates
        primary key (wTId)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWidgetTemplates') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWidgetTemplates') and name ='wTId'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWidgetTemplates','column','wTId'

execute sp_addextendedproperty 'MS_Description', 'START WITH 1000 IGNORED', 'user', dbo, 'table', 'wwWidgetTemplates','column','wTId'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWidgetTemplates') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWidgetTemplates') and name ='dirID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWidgetTemplates','column','dirID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDirTree.dirId', 'user', dbo, 'table', 'wwWidgetTemplates','column','dirID'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWidgetTemplates') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWidgetTemplates') and name ='owner'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWidgetTemplates','column','owner'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwWidgetTemplates','column','owner'

/*  candidate key  */
if not exists (select * from dbo.sysindexes where name = 'wwWidgetTemplates_name'  and id = object_id('wwWidgetTemplates'))
if exists (select * from dbo.sysobjects where id =  object_id('wwWidgetTemplates')) -- test that table exists
create unique index wwWidgetTemplates_name on wwWidgetTemplates(dirID,name);



if not exists (select * from dbo.sysobjects where id = object_id('wwWorkSpaceFavorites'))
create table wwWorkSpaceFavorites(
  userID         int          not null, /* foreign key to wwUsers.userId */
  wSID           int          not null, /* foreign key to wwWorkspaces.WSID */
  name           nvarchar(100) not null,
 constraint pk_wwWorkSpaceFavorites
        primary key (userID, wSID)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWorkSpaceFavorites') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWorkSpaceFavorites') and name ='userID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWorkSpaceFavorites','column','userID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwWorkSpaceFavorites','column','userID'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWorkSpaceFavorites') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWorkSpaceFavorites') and name ='wSID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWorkSpaceFavorites','column','wSID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwWorkspaces.WSID', 'user', dbo, 'table', 'wwWorkSpaceFavorites','column','wSID'



if not exists (select * from dbo.sysobjects where id = object_id('wwWorkSpaceHomeDir'))
create table wwWorkSpaceHomeDir(
  userID         int          not null, /* foreign key to wwUsers.userId */
  dirID          int          not null,
 constraint pk_wwWorkSpaceHomeDir
        primary key (userID)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWorkSpaceHomeDir') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWorkSpaceHomeDir') and name ='userID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWorkSpaceHomeDir','column','userID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwWorkSpaceHomeDir','column','userID'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWorkSpaceHomeDir') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWorkSpaceHomeDir') and name ='dirID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWorkSpaceHomeDir','column','dirID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDirTree.dirId', 'user', dbo, 'table', 'wwWorkSpaceHomeDir','column','dirID'



if not exists (select * from dbo.sysobjects where id = object_id('wwWorkSpaceRecent'))
create table wwWorkSpaceRecent(
  userID         int          not null, /* foreign key to wwUsers.userId */
  wSID           int          not null, /* foreign key to wwWorkspaces.WSID */
  timeAccessed   datetime     not null,
 constraint pk_wwWorkSpaceRecent
        primary key (userID, wSID)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWorkSpaceRecent') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWorkSpaceRecent') and name ='userID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWorkSpaceRecent','column','userID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwWorkSpaceRecent','column','userID'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWorkSpaceRecent') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWorkSpaceRecent') and name ='wSID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWorkSpaceRecent','column','wSID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwWorkspaces.WSID', 'user', dbo, 'table', 'wwWorkSpaceRecent','column','wSID'



if not exists (select * from dbo.sysobjects where id = object_id('wwWorkspaces'))
create table wwWorkspaces(
  wSID           int          identity(1,1)  not null,
  dirID          int          not null, /* foreign key to wwDirTree.dirId */
  name           nvarchar(100) not null,
  data           nvarchar(max) not null,
  owner          int          not null, /* foreign key to wwUsers.userId */
  dateCreated    datetime     not null,
  dateUpdated    datetime     null,
  updatedBy      int          null, /* foreign key to wwUsers.userId[nullable] */
  idguid         nvarchar(36) not null,
 constraint pk_wwWorkspaces
        primary key (wSID)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWorkspaces') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWorkspaces') and name ='dirID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWorkspaces','column','dirID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDirTree.dirId', 'user', dbo, 'table', 'wwWorkspaces','column','dirID'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWorkspaces') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWorkspaces') and name ='owner'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWorkspaces','column','owner'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwWorkspaces','column','owner'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwWorkspaces') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwWorkspaces') and name ='updatedBy'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwWorkspaces','column','updatedBy'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId[nullable]', 'user', dbo, 'table', 'wwWorkspaces','column','updatedBy'

/*  candidate key  */
if not exists (select * from dbo.sysindexes where name = 'wwWorkspaces1'  and id = object_id('wwWorkspaces'))
if exists (select * from dbo.sysobjects where id =  object_id('wwWorkspaces')) -- test that table exists
create unique index wwWorkspaces1 on wwWorkspaces(dirID,name);

alter table wwDataPermissions with nocheck add constraint wwDataPermissions_1_ref foreign key(dataPermissionID) references wwDataPermissionsDef(id);

alter table wwDirTree with nocheck add constraint wwDirTree_1_ref foreign key(owner) references wwUsers(userId);

-- [nullable]  / properties 
alter table wwEntityModel with nocheck add constraint wwEntityModel_1_ref foreign key(updatedBy) references wwUsers(userId);

alter table wwEntityModelDiagram with nocheck add constraint wwEntityModelDiagram_1_ref foreign key(dataSourceId) references wwDataSources(id);

alter table wwResource with nocheck add constraint wwResource_1_ref foreign key(dirId) references wwDirTree(dirid);

alter table wwSQLTestsParmValues with nocheck add constraint wwSQLTestsParmValues_1_ref foreign key(QueryID) references wwSQLTests(Id);

alter table wwSessionStore with nocheck add constraint wwSessionStore_1_ref foreign key(userId) references wwUsers(userId);

alter table wwStatistics with nocheck add constraint wwStatistics_1_ref foreign key(AQLID) references wwStatAQL(Id);
alter table wwStatistics with nocheck add constraint wwStatistics_2_ref foreign key(SQLID) references wwStatSQL(Id);
alter table wwStatistics with nocheck add constraint wwStatistics_3_ref foreign key(ParamID) references wwStatParams(Id);
alter table wwStatistics with nocheck add constraint wwStatistics_4_ref foreign key(UserID) references wwUsers(userId);

-- [nullable]  / properties 
alter table wwTheme with nocheck add constraint wwTheme_1_ref foreign key(updatedBy) references wwUsers(userId);

alter table wwUserGroupMembers with nocheck add constraint wwUserGroupMembers_1_ref foreign key(groupId) references wwUserGroups(id);

alter table wwUserGroups with nocheck add constraint wwUserGroups_1_ref foreign key(owner) references wwUsers(userId);

alter table wwUserTokenStore with nocheck add constraint wwUserTokenStore_1_ref foreign key(userID) references wwUsers(userId);

alter table wwWidgetTemplates with nocheck add constraint wwWidgetTemplates_1_ref foreign key(dirID) references wwDirTree(dirId);
alter table wwWidgetTemplates with nocheck add constraint wwWidgetTemplates_2_ref foreign key(owner) references wwUsers(userId);

alter table wwWorkSpaceFavorites with nocheck add constraint wwWorkSpaceFavorites_1_ref foreign key(userID) references wwUsers(userId);
alter table wwWorkSpaceFavorites with nocheck add constraint wwWorkSpaceFavorites_2_ref foreign key(wSID) references wwWorkspaces(WSID);

alter table wwWorkSpaceHomeDir with nocheck add constraint wwWorkSpaceHomeDir_1_ref foreign key(userID) references wwUsers(userId);
alter table wwWorkSpaceHomeDir with nocheck add constraint wwWorkSpaceHomeDir_2_ref foreign key(dirID) references wwDirTree(dirId);

alter table wwWorkSpaceRecent with nocheck add constraint wwWorkSpaceRecent_1_ref foreign key(userID) references wwUsers(userId);
alter table wwWorkSpaceRecent with nocheck add constraint wwWorkSpaceRecent_2_ref foreign key(wSID) references wwWorkspaces(WSID);

alter table wwWorkspaces with nocheck add constraint wwWorkspaces_1_ref foreign key(dirID) references wwDirTree(dirId);
alter table wwWorkspaces with nocheck add constraint wwWorkspaces_2_ref foreign key(owner) references wwUsers(userId);
-- [nullable]  / properties 
alter table wwWorkspaces with nocheck add constraint wwWorkspaces_3_ref foreign key(updatedBy) references wwUsers(userId);
