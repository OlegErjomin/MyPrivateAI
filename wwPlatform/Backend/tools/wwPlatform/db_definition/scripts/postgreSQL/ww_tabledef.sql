/* Script for database version 035 - PostgreSQL                                  */
/* Converted from the MS-SQL version (generated 2026.03.18 by Alexander Gostintsev) */
/* Requires PostgreSQL 11 or later (INCLUDE indexes).                              */
/*
  Type mapping used:
    int identity(1,1) -> integer generated always as identity
                         (like MS-SQL: explicit ids are rejected unless the insert says
                          OVERRIDING SYSTEM VALUE - the equivalent of SET IDENTITY_INSERT ON)
    int               -> integer
    bigint            -> bigint
    numeric(5,0)      -> smallint
    bit               -> smallint     (keeps 0/1 integer semantics; PG boolean rejects 0/1 ints)
    float             -> double precision
    nvarchar(n)       -> varchar(n)
    nvarchar(max)     -> text
    varbinary(max)    -> bytea
    datetime          -> timestamp(3) (MS-SQL datetime has ~3 ms precision)
    MS_Description extended properties -> COMMENT ON
*/


create table if not exists wwAppPermissions(
  groupOrUserID  integer      not null,
  permissionId   integer      not null,
 constraint pk_wwAppPermissions
        primary key (groupOrUserID, permissionId)  /* defined as databasekey */ );




create table if not exists wwAppSettings(
  name           varchar(100) not null,
  JSONValue      text         not null,
  EnvVarName     varchar(255) null
);




create table if not exists wwDBTableCounters(
  TableName      varchar(30)  not null,
  counter        integer      not null,
 constraint pk_wwDBTableCounters
        primary key (TableName)  /* defined as databasekey */ );




create table if not exists wwDataPermissions(
  dataPermissionID integer    not null, /* foreign key to wwDataPermissionsDef.id */
  aql            text         null,
  userID         integer      null
);

comment on column wwDataPermissions.dataPermissionID is 'foreign key to wwDataPermissionsDef.id';



create table if not exists wwDataPermissionsDef(
  id             integer      generated always as identity  not null,
  dataSourceId   integer      not null,
  entity         varchar(100) not null,
  title          varchar(100) null,
  dataPermissions integer     not null,
  dataFilter     text         null,
  groupID        integer      not null,
 constraint pk_wwDataPermissionsDef
        primary key (id)  /* defined as databasekey */ );




create table if not exists wwDataSources(
  Id             integer      generated always as identity  not null,
  Name           varchar(100) not null,
  ConnectionString text       not null,
  TimeZone       text         not null,
  analyzeOnStartup smallint   not null,
  serverType     integer      not null,
 constraint pk_wwDataSources
        primary key (Id)  /* defined as databasekey */ );

/*  candidate key  */
create unique index if not exists wwDataSources_Name on wwDataSources(Name);



create table if not exists wwDirPermissions(
  userID         integer      not null,
  dirID          integer      not null,
  permissionsAdded integer    not null,
  permissionsDenied integer   not null,
 constraint pk_wwDirPermissions
        primary key (userID, dirID)  /* defined as databasekey */ );




create table if not exists wwDirPermissionsDef(
  id             integer      not null,
  description    varchar(20)  not null,
 constraint pk_wwDirPermissionsDef
        primary key (id)  /* defined as databasekey */ );




create table if not exists wwDirTree(
  dirID          integer      generated always as identity  not null,
  name           varchar(100) not null,
  parent         integer      not null,
  owner          integer      not null,
 constraint pk_wwDirTree
        primary key (dirID)  /* defined as databasekey */ );

comment on column wwDirTree.owner is 'foreign key to wwUsers.userId';



create table if not exists wwEntityModel(
  dataSourceId   integer      not null,
  data           text         not null,
  dateSaved      timestamp(3) not null,
  updatedBy      integer      not null,
 constraint pk_wwEntityModel
        primary key (dataSourceId)  /* defined as databasekey */ );

comment on table wwEntityModel is 'Leo:';

comment on column wwEntityModel.updatedBy is 'foreign key to wwUsers.userId[nullable]';



create table if not exists wwEntityModelDiagram(
  dataSourceId   integer      not null, /* foreign key to wwDataSources.id */
  name           varchar(1024) not null,
  layoutData     text         not null,
 constraint pk_wwEntityModelDiagram
        primary key (dataSourceId, name)  /* defined as databasekey */ );

comment on column wwEntityModelDiagram.dataSourceId is 'foreign key to wwDataSources.id';



create table if not exists wwExport(
  Id             integer      generated always as identity  not null,
  Name           varchar(1024) not null,
  ExportContent  text         not null,
  whenUpdated    timestamp(3) not null,
 constraint pk_wwExport
        primary key (Id)  /* defined as databasekey */ );




create table if not exists wwImages(
  id             integer      generated always as identity  not null,
  name           varchar(255) not null,
  prefix         varchar(1024) not null, /*  ?  */
  mime           varchar(50)  not null,
  image          bytea        not null,
 constraint pk_wwImages
        primary key (id)  /* defined as databasekey */ );

comment on column wwImages.prefix is '?';



create table if not exists wwNewDevices(
  Id             integer      generated always as identity  not null,
  UserID         integer      not null,
  Fingerprint    text         not null,
  Time           timestamp(3) not null,
  Token          text         null,
  DeviceName     text         not null,
  Approved       smallint     not null
);




create table if not exists wwResource(
  guid           varchar(40)  not null,
  dirId          integer      not null, /* foreign key to wwDirTree.dirid */
  Name           varchar(255) not null,
  dateUpdated    timestamp(3) not null,
  MimeType       varchar(100) null,
  Data           bytea        null,
  Thumbnail      bytea        null,
 constraint pk_wwResource
        primary key (guid)  /* defined as databasekey */ );

comment on column wwResource.dirId is 'foreign key to wwDirTree.dirid';



create table if not exists wwRoles(
  id             integer      not null,
  name           varchar(100) not null,
  permissions    integer      not null,
 constraint pk_wwRoles
        primary key (id)  /* defined as databasekey */ );

comment on table wwRoles is 'Table for Enum of the Roles';

comment on column wwRoles.permissions is '?';



create table if not exists wwSQLTests(
  Id             integer      generated always as identity  not null,
  dataSourceId   integer      not null,
  AQL            text         not null,
  SQL            text         not null,
 constraint pk_wwSQLTests
        primary key (Id)  /* defined as databasekey */ );




create table if not exists wwSQLTestsParmValues(
  Id             integer      generated always as identity  not null,
  QueryID        integer      not null, /* foreign key to wwSQLTests.Id */
  ParamValueList text         not null,
 constraint pk_wwSQLTestsParmValues
        primary key (Id)  /* defined as databasekey */ );

comment on column wwSQLTestsParmValues.QueryID is 'foreign key to wwSQLTests.Id';



create table if not exists wwSessionStore(
  SessionId      integer      generated always as identity  not null,
  userId         integer      not null, /* foreign key to wwUsers.userId */
  authSourceType integer      not null,
  authSourceId   varchar(255),
  samlSessionIndex varchar(50),
  samlSubject    varchar(255),
  oidTokens      varchar(4000),
  refreshToken   varchar(64)  not null,
  prevRefreshToken varchar(64),
  issuedAt       timestamp(3) not null,
  lastUsedAt     timestamp(3) not null,
  expiresAt      timestamp(3) not null,
  idleExpiresAt  timestamp(3) not null,
  prevExpiresAt  timestamp(3) null,
 constraint pk_wwSessionStore
        primary key (SessionId)  /* defined as databasekey */ );

comment on column wwSessionStore.userId is 'foreign key to wwUsers.userId';



create table if not exists wwStatAQL(
  Id             integer      generated always as identity  not null,
  AQL            text         not null,
  Hash           varchar(30)  not null,
 constraint pk_wwStatAQL
        primary key (Id)  /* defined as databasekey */ );

/*  candidate key  */
create unique index if not exists wwStatAQL_Hash on wwStatAQL(Hash);



create table if not exists wwStatErrors(
  Id             integer      generated always as identity  not null,
  QueryID        integer      not null,
  Error          varchar(1024) not null,
 constraint pk_wwStatErrors
        primary key (Id)  /* defined as databasekey */ );




create table if not exists wwStatParams(
  Id             integer      generated always as identity  not null,
  Params         text         not null,
  Hash           varchar(30)  not null,
 constraint pk_wwStatParams
        primary key (Id)  /* defined as databasekey */ );

/*  candidate key  */
create unique index if not exists wwStatParams_Hash on wwStatParams(Hash);



create table if not exists wwStatSQL(
  Id             integer      generated always as identity  not null,
  SQL            text         not null,
  Hash           varchar(30)  not null,
 constraint pk_wwStatSQL
        primary key (Id)  /* defined as databasekey */ );

/*  candidate key  */
create unique index if not exists wwStatSQL_Hash on wwStatSQL(Hash);



create table if not exists wwStateStorage(
  id             integer      generated always as identity  not null,
  data           text         not null,
  dateReferred   timestamp(3) null,
 constraint pk_wwStateStorage
        primary key (id)  /* defined as databasekey */ );




create table if not exists wwStatistics(
  ID             integer      generated always as identity  not null,
  AQLID          integer      not null, /* foreign key to wwStatAQL.Id */
  SQLID          integer      not null, /* foreign key to wwStatSQL.Id */
  ParamID        integer      not null, /* foreign key to wwStatParams.Id */
  DataSourceID   integer      not null,
  UserID         integer      not null, /* foreign key to wwUsers.userId */
  WSID           integer      not null,
  WidgetID       bigint       not null,
  startCall      timestamp(3) not null,
  queryTime      double precision not null,
  succeeded      smallint     not null,
 constraint pk_wwStatistics
        primary key (ID)  /* defined as databasekey */ );

comment on column wwStatistics.AQLID is 'foreign key to wwStatAQL.Id';

comment on column wwStatistics.SQLID is 'foreign key to wwStatSQL.Id';

comment on column wwStatistics.ParamID is 'foreign key to wwStatParams.Id';

comment on column wwStatistics.UserID is 'foreign key to wwUsers.userId';

create index if not exists IX_wwStatistics on wwStatistics(startCall) include (succeeded, DataSourceID, UserID, SQLID);



create table if not exists wwTheme(
  id             integer      generated always as identity  not null,
  name           varchar(100) not null, /*  systemuniqueue - fixed by making name primary key  */
  data           text         not null,
  whenUpdated    timestamp(3) not null,
  updatedBy      integer      not null,
 constraint pk_wwTheme
        primary key (id)  /* defined as databasekey */ );

comment on column wwTheme.name is 'systemuniqueue - fixed by making name primary key';

comment on column wwTheme.updatedBy is 'foreign key to wwUsers.userId[nullable]';

/*  candidate key  */
create unique index if not exists wwTheme_name on wwTheme(name);



create table if not exists wwUserGroupMembers(
  groupId        integer      not null, /* foreign key to wwUserGroups.id */
  groupOrUserID  integer      not null,
 constraint pk_wwUserGroupMembers
        primary key (groupId, groupOrUserID)  /* defined as databasekey */ );

comment on column wwUserGroupMembers.groupId is 'foreign key to wwUserGroups.id';

comment on column wwUserGroupMembers.groupOrUserID is 'what is this';



create table if not exists wwUserGroups(
  id             integer      generated always as identity  not null,
  owner          integer      not null, /* foreign key to wwUsers.userId */
  name           varchar(100) not null,
  description    varchar(255) not null,
 constraint pk_wwUserGroups
        primary key (id)  /* defined as databasekey */ );

comment on column wwUserGroups.owner is 'foreign key to wwUsers.userId';

/*  candidate key  */
create unique index if not exists wwUserGroups_name on wwUserGroups(name);



create table if not exists wwUserTokenStore(
  userToken      varchar(22)  not null,
  lastUsed       timestamp(3) not null,
  userID         integer      not null,
 constraint pk_wwUserTokenStore
        primary key (userToken)  /* defined as databasekey */ );

comment on column wwUserTokenStore.userID is 'foreign key to wwUsers.userId';



create table if not exists wwUsers(
  userId         integer      generated always as identity  not null,
  loweredLogin   varchar(100) not null, /*  loginname lowercase  */
  displayName    varchar(100) not null,
  loweredEmail   varchar(100) not null,
  password       varchar(255) not null,
  isActive       smallint     default 1 not null,
  isLockedOut    smallint     default 0 not null,
  createDate     timestamp(3) not null,
  lastLoginDate  timestamp(3) null,
  lastPasswordChangeDate timestamp(3) null,
  lastLockoutDate timestamp(3) null,
  failedPasswordAttemptCount integer default 0 not null,
  timeStampPWReset timestamp(3) null,
  tokenForPWReset varchar(100),
  lastAccessDate timestamp(3) null,
  objectGUID     varchar(36)  null,
  algorithm      integer      default 0 not null,
 constraint pk_wwUsers
        primary key (userId)  /* defined as databasekey */ );

comment on column wwUsers.loweredLogin is 'loginname lowercase';

/*  candidate key  */
create unique index if not exists wwUsers_loweredLogin on wwUsers(loweredLogin);

/*  candidate key  */
create unique index if not exists wwUsers_displayName on wwUsers(displayName);

/*  candidate key  */
create index if not exists wwUsers_loweredEmail on wwUsers(loweredEmail);



create table if not exists wwVersion(
  versionStr     varchar(10)  not null,
  dataVersion    integer      default 0 not null
);

comment on table wwVersion is 'Leo:';



insert into wwVersion(versionStr,dataVersion) values('035',0);


create table if not exists wwWSUsage(
  UserID         integer      not null,
  WSID           integer      not null,
  Time           timestamp(3) not null
);




create table if not exists wwWidgetTemplates(
  wTId           integer      generated always as identity  not null, /*  START WITH 1000 IGNORED  */
  dirID          integer      not null, /* foreign key to wwDirTree.dirId */
  name           varchar(100) not null,
  data           text         not null,
  owner          integer      not null,
 constraint pk_wwWidgetTemplates
        primary key (wTId)  /* defined as databasekey */ );

comment on column wwWidgetTemplates.wTId is 'START WITH 1000 IGNORED';

comment on column wwWidgetTemplates.dirID is 'foreign key to wwDirTree.dirId';

comment on column wwWidgetTemplates.owner is 'foreign key to wwUsers.userId';

/*  candidate key  */
create unique index if not exists wwWidgetTemplates_name on wwWidgetTemplates(dirID,name);



create table if not exists wwWorkSpaceFavorites(
  userID         integer      not null, /* foreign key to wwUsers.userId */
  wSID           integer      not null, /* foreign key to wwWorkspaces.WSID */
  name           varchar(100) not null,
 constraint pk_wwWorkSpaceFavorites
        primary key (userID, wSID)  /* defined as databasekey */ );

comment on column wwWorkSpaceFavorites.userID is 'foreign key to wwUsers.userId';

comment on column wwWorkSpaceFavorites.wSID is 'foreign key to wwWorkspaces.WSID';



create table if not exists wwWorkSpaceHomeDir(
  userID         integer      not null, /* foreign key to wwUsers.userId */
  dirID          integer      not null,
 constraint pk_wwWorkSpaceHomeDir
        primary key (userID)  /* defined as databasekey */ );

comment on column wwWorkSpaceHomeDir.userID is 'foreign key to wwUsers.userId';

comment on column wwWorkSpaceHomeDir.dirID is 'foreign key to wwDirTree.dirId';



create table if not exists wwWorkSpaceRecent(
  userID         integer      not null, /* foreign key to wwUsers.userId */
  wSID           integer      not null, /* foreign key to wwWorkspaces.WSID */
  timeAccessed   timestamp(3) not null,
 constraint pk_wwWorkSpaceRecent
        primary key (userID, wSID)  /* defined as databasekey */ );

comment on column wwWorkSpaceRecent.userID is 'foreign key to wwUsers.userId';

comment on column wwWorkSpaceRecent.wSID is 'foreign key to wwWorkspaces.WSID';



create table if not exists wwWorkspaces(
  wSID           integer      generated always as identity  not null,
  dirID          integer      not null, /* foreign key to wwDirTree.dirId */
  name           varchar(100) not null,
  data           text         not null,
  owner          integer      not null, /* foreign key to wwUsers.userId */
  dateCreated    timestamp(3) not null,
  dateUpdated    timestamp(3) null,
  updatedBy      integer      null, /* foreign key to wwUsers.userId[nullable] */
  idguid         varchar(36)  not null,
 constraint pk_wwWorkspaces
        primary key (wSID)  /* defined as databasekey */ );

comment on column wwWorkspaces.dirID is 'foreign key to wwDirTree.dirId';

comment on column wwWorkspaces.owner is 'foreign key to wwUsers.userId';

comment on column wwWorkspaces.updatedBy is 'foreign key to wwUsers.userId[nullable]';

/*  candidate key  */
create unique index if not exists wwWorkspaces1 on wwWorkspaces(dirID,name);


/* Foreign keys. MS-SQL "WITH NOCHECK" is not needed here: the tables are empty when these are created. */
alter table wwDataPermissions add constraint wwDataPermissions_1_ref foreign key(dataPermissionID) references wwDataPermissionsDef(id);

alter table wwDirTree add constraint wwDirTree_1_ref foreign key(owner) references wwUsers(userId);

-- [nullable]  / properties
alter table wwEntityModel add constraint wwEntityModel_1_ref foreign key(updatedBy) references wwUsers(userId);

alter table wwEntityModelDiagram add constraint wwEntityModelDiagram_1_ref foreign key(dataSourceId) references wwDataSources(id);

alter table wwResource add constraint wwResource_1_ref foreign key(dirId) references wwDirTree(dirid);

alter table wwSQLTestsParmValues add constraint wwSQLTestsParmValues_1_ref foreign key(QueryID) references wwSQLTests(Id);

alter table wwSessionStore add constraint wwSessionStore_1_ref foreign key(userId) references wwUsers(userId);

alter table wwStatistics add constraint wwStatistics_1_ref foreign key(AQLID) references wwStatAQL(Id);
alter table wwStatistics add constraint wwStatistics_2_ref foreign key(SQLID) references wwStatSQL(Id);
alter table wwStatistics add constraint wwStatistics_3_ref foreign key(ParamID) references wwStatParams(Id);
alter table wwStatistics add constraint wwStatistics_4_ref foreign key(UserID) references wwUsers(userId);

-- [nullable]  / properties
alter table wwTheme add constraint wwTheme_1_ref foreign key(updatedBy) references wwUsers(userId);

alter table wwUserGroupMembers add constraint wwUserGroupMembers_1_ref foreign key(groupId) references wwUserGroups(id);

alter table wwUserGroups add constraint wwUserGroups_1_ref foreign key(owner) references wwUsers(userId);

alter table wwUserTokenStore add constraint wwUserTokenStore_1_ref foreign key(userID) references wwUsers(userId);

alter table wwWidgetTemplates add constraint wwWidgetTemplates_1_ref foreign key(dirID) references wwDirTree(dirId);
alter table wwWidgetTemplates add constraint wwWidgetTemplates_2_ref foreign key(owner) references wwUsers(userId);

alter table wwWorkSpaceFavorites add constraint wwWorkSpaceFavorites_1_ref foreign key(userID) references wwUsers(userId);
alter table wwWorkSpaceFavorites add constraint wwWorkSpaceFavorites_2_ref foreign key(wSID) references wwWorkspaces(WSID);

alter table wwWorkSpaceHomeDir add constraint wwWorkSpaceHomeDir_1_ref foreign key(userID) references wwUsers(userId);
alter table wwWorkSpaceHomeDir add constraint wwWorkSpaceHomeDir_2_ref foreign key(dirID) references wwDirTree(dirId);

alter table wwWorkSpaceRecent add constraint wwWorkSpaceRecent_1_ref foreign key(userID) references wwUsers(userId);
alter table wwWorkSpaceRecent add constraint wwWorkSpaceRecent_2_ref foreign key(wSID) references wwWorkspaces(WSID);

alter table wwWorkspaces add constraint wwWorkspaces_1_ref foreign key(dirID) references wwDirTree(dirId);
alter table wwWorkspaces add constraint wwWorkspaces_2_ref foreign key(owner) references wwUsers(userId);
-- [nullable]  / properties
alter table wwWorkspaces add constraint wwWorkspaces_3_ref foreign key(updatedBy) references wwUsers(userId);


/* The database procedures: */
/* EnumeratedDaysfromTo - not in the MS-SQL tabledef, but its drop script removes it, so it is
   defined here (ported from the Oracle version). Returns every day from dateFrom to dateTo inclusive.
   Usage: select * from EnumeratedDaysfromTo(d1, d2) */
create or replace function EnumeratedDaysfromTo(dateFrom timestamp, dateTo timestamp)
returns setof timestamp
language sql immutable
as $$
  select generate_series(dateFrom, dateTo, interval '1 day');
$$;
