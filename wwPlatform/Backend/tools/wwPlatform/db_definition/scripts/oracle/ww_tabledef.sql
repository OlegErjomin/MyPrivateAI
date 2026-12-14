create table wwAppPermissions(
  groupOrUserID  number(10)   not null,
  permissionId   number(10)   not null,
 constraint pk_wwAppPermissions
        primary key (groupOrUserID, permissionId)  /* defined as databasekey */ )
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwAppPermissions  allocate extent
/



create table wwAppSettings(
  name           varchar2(100 char) not null,
  JSONValue      clob         not null,
  EnvVarName     varchar2(255 char) null
)
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwAppSettings  allocate extent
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



create sequence seq_wwDataSources Start With 3601
/


create or replace trigger trg_id_wwDataSources
  before insert on wwDataSources
  for each row
  begin
    select seq_wwDataSources.nextval into :new.Id from dual;
  end;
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



create table wwDirPermissionsDef(
  id             number(10)   not null,
  description    varchar2(20 char) not null,
 constraint pk_wwDirPermissionsDef
        primary key (id)  /* defined as databasekey */ )
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwDirPermissionsDef  allocate extent
/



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


create sequence seq_wwDirTree Start With 3601
/


create or replace trigger trg_id_wwDirTree
  before insert on wwDirTree
  for each row
  begin
    select seq_wwDirTree.nextval into :new.dirID from dual;
  end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwDirTree  allocate extent
/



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



create table wwExport(
  Id             number(10)   not null,
  Name           varchar2(1024 char) not null,
  ExportContent  clob         not null,
  whenUpdated    date         not null,
 constraint pk_wwExport
        primary key (Id)  /* defined as databasekey */ )
/



create sequence seq_wwExport Start With 3601
/


create or replace trigger trg_id_wwExport
  before insert on wwExport
  for each row
  begin
    select seq_wwExport.nextval into :new.Id from dual;
  end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwExport  allocate extent
/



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


create sequence seq_wwImages Start With 3601
/


create or replace trigger trg_id_wwImages
  before insert on wwImages
  for each row
  begin
    select seq_wwImages.nextval into :new.id from dual;
  end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwImages  allocate extent
/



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



create sequence seq_wwNewDevices Start With 3601
/


create or replace trigger trg_id_wwNewDevices
  before insert on wwNewDevices
  for each row
  begin
    select seq_wwNewDevices.nextval into :new.Id from dual;
  end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwNewDevices  allocate extent
/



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



create table wwSQLTests(
  Id             number(10)   not null,
  dataSourceId   number(10)   not null,
  AQL            clob         not null,
  SQL            clob         not null,
 constraint pk_wwSQLTests
        primary key (Id)  /* defined as databasekey */ )
/



create sequence seq_wwSQLTests Start With 3601
/


create or replace trigger trg_id_wwSQLTests
  before insert on wwSQLTests
  for each row
  begin
    select seq_wwSQLTests.nextval into :new.Id from dual;
  end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwSQLTests  allocate extent
/



create table wwSQLTestsParmValues(
  Id             number(10)   not null,
  QueryID        number(10)   not null, /* foreign key to wwSQLTests.Id */
  ParamValueList clob         not null,
 constraint pk_wwSQLTestsParmValues
        primary key (Id)  /* defined as databasekey */ )
/


comment on column wwSQLTestsParmValues.QueryID IS 'foreign key to wwSQLTests.Id'
/


create sequence seq_wwSQLTestsParmValues Start With 3601
/


create or replace trigger trg_id_wwSQLTestsParmValues
  before insert on wwSQLTestsParmValues
  for each row
  begin
    select seq_wwSQLTestsParmValues.nextval into :new.Id from dual;
  end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwSQLTestsParmValues  allocate extent
/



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
  prevExpiresAt  date         null,
 constraint pk_wwSessionStore
        primary key (SessionId)  /* defined as databasekey */ )
/


comment on column wwSessionStore.userId IS 'foreign key to wwUsers.userId'
/


create sequence seq_wwSessionStore Start With 3601
/


create or replace trigger trg_id_wwSessionStore
  before insert on wwSessionStore
  for each row
  begin
    select seq_wwSessionStore.nextval into :new.SessionId from dual;
  end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwSessionStore  allocate extent
/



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



create table wwStatErrors(
  Id             number(10)   not null,
  QueryID        number(10)   not null,
  Error          varchar2(1024 char) not null,
 constraint pk_wwStatErrors
        primary key (Id)  /* defined as databasekey */ )
/



create sequence seq_wwStatErrors Start With 3601
/


create or replace trigger trg_id_wwStatErrors
  before insert on wwStatErrors
  for each row
  begin
    select seq_wwStatErrors.nextval into :new.Id from dual;
  end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwStatErrors  allocate extent
/



create table wwStatParams(
  Id             number(10)   not null,
  Params         clob         not null,
  Hash           varchar2(30 char) not null,
 constraint pk_wwStatParams
        primary key (Id)  /* defined as databasekey */ )
/



create sequence seq_wwStatParams Start With 3601
/


create or replace trigger trg_id_wwStatParams
  before insert on wwStatParams
  for each row
  begin
    select seq_wwStatParams.nextval into :new.Id from dual;
  end;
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



create table wwStateStorage(
  id             number(10)   not null,
  data           clob         not null,
  dateReferred   date         null,
 constraint pk_wwStateStorage
        primary key (id)  /* defined as databasekey */ )
/



create sequence seq_wwStateStorage Start With 3601
/


create or replace trigger trg_id_wwStateStorage
  before insert on wwStateStorage
  for each row
  begin
    select seq_wwStateStorage.nextval into :new.id from dual;
  end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwStateStorage  allocate extent
/



create table wwStatistics(
  ID             number(10)   not null,
  AQLID          number(10)   not null, /* foreign key to wwStatAQL.Id */
  SQLID          number(10)   not null, /* foreign key to wwStatSQL.Id */
  ParamID        number(10)   not null, /* foreign key to wwStatParams.Id */
  DataSourceID   number(10)   not null,
  UserID         number(10)   not null, /* foreign key to wwUsers.userId */
  WSID           number(10)   not null,
  WidgetID       number(19,0) not null,
  startCall      date         not null,
  queryTime      real         not null,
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


create sequence seq_wwTheme Start With 3601
/


create or replace trigger trg_id_wwTheme
  before insert on wwTheme
  for each row
  begin
    select seq_wwTheme.nextval into :new.id from dual;
  end;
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


create sequence seq_wwUserGroups Start With 3601
/


create or replace trigger trg_id_wwUserGroups
  before insert on wwUserGroups
  for each row
  begin
    select seq_wwUserGroups.nextval into :new.id from dual;
  end;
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


create sequence seq_wwUsers Start With 3601
/


create or replace trigger trg_id_wwUsers
  before insert on wwUsers
  for each row
  begin
    select seq_wwUsers.nextval into :new.userId from dual;
  end;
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



create table wwWSUsage(
  UserID         number(10)   not null,
  WSID           number(10)   not null,
  Time           date         not null
)
/



/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwWSUsage  allocate extent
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


create sequence seq_wwWidgetTemplates Start With 3601
/


create or replace trigger trg_id_wwWidgetTemplates
  before insert on wwWidgetTemplates
  for each row
  begin
    select seq_wwWidgetTemplates.nextval into :new.wTId from dual;
  end;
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


create sequence seq_wwWorkspaces Start With 3601
/


create or replace trigger trg_id_wwWorkspaces
  before insert on wwWorkspaces
  for each row
  begin
    select seq_wwWorkspaces.nextval into :new.wSID from dual;
  end;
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

alter table wwDataPermissions add constraint wwDataPermissions_1_ref foreign key(dataPermissionID) references wwDataPermissionsDef(id);
/

alter table wwDirTree add constraint wwDirTree_1_ref foreign key(owner) references wwUsers(userId);
/

-- [nullable]  / properties 
alter table wwEntityModel add constraint wwEntityModel_1_ref foreign key(updatedBy) references wwUsers(userId);
/

alter table wwEntityModelDiagram add constraint wwEntityModelDiagram_1_ref foreign key(dataSourceId) references wwDataSources(id);
/

alter table wwResource add constraint wwResource_1_ref foreign key(dirId) references wwDirTree(dirid);
/

alter table wwSQLTestsParmValues add constraint wwSQLTestsParmValues_1_ref foreign key(QueryID) references wwSQLTests(Id);
/

alter table wwSessionStore add constraint wwSessionStore_1_ref foreign key(userId) references wwUsers(userId);
/

alter table wwStatistics add constraint wwStatistics_1_ref foreign key(AQLID) references wwStatAQL(Id);
/

alter table wwStatistics add constraint wwStatistics_2_ref foreign key(SQLID) references wwStatSQL(Id);
/

alter table wwStatistics add constraint wwStatistics_3_ref foreign key(ParamID) references wwStatParams(Id);
/

alter table wwStatistics add constraint wwStatistics_4_ref foreign key(UserID) references wwUsers(userId);
/

-- [nullable]  / properties 
alter table wwTheme add constraint wwTheme_1_ref foreign key(updatedBy) references wwUsers(userId);
/

alter table wwUserGroupMembers add constraint wwUserGroupMembers_1_ref foreign key(groupId) references wwUserGroups(id);
/

alter table wwUserGroups add constraint wwUserGroups_1_ref foreign key(owner) references wwUsers(userId);
/

alter table wwUserTokenStore add constraint wwUserTokenStore_1_ref foreign key(userID) references wwUsers(userId);
/

alter table wwWidgetTemplates add constraint wwWidgetTemplates_1_ref foreign key(dirID) references wwDirTree(dirId);
/

alter table wwWidgetTemplates add constraint wwWidgetTemplates_2_ref foreign key(owner) references wwUsers(userId);
/

alter table wwWorkSpaceFavorites add constraint wwWorkSpaceFavorites_1_ref foreign key(userID) references wwUsers(userId);
/

alter table wwWorkSpaceFavorites add constraint wwWorkSpaceFavorites_2_ref foreign key(wSID) references wwWorkspaces(WSID);
/

alter table wwWorkSpaceHomeDir add constraint wwWorkSpaceHomeDir_1_ref foreign key(userID) references wwUsers(userId);
/
alter table wwWorkSpaceHomeDir add constraint wwWorkSpaceHomeDir_2_ref foreign key(dirID) references wwDirTree(dirId);
/

alter table wwWorkSpaceRecent add constraint wwWorkSpaceRecent_1_ref foreign key(userID) references wwUsers(userId);
/
alter table wwWorkSpaceRecent add constraint wwWorkSpaceRecent_2_ref foreign key(wSID) references wwWorkspaces(WSID);
/

alter table wwWorkspaces add constraint wwWorkspaces_1_ref foreign key(dirID) references wwDirTree(dirId);
/
alter table wwWorkspaces add constraint wwWorkspaces_2_ref foreign key(owner) references wwUsers(userId);
/
-- [nullable]  / properties 
alter table wwWorkspaces add constraint wwWorkspaces_3_ref foreign key(updatedBy) references wwUsers(userId);
/

/* The database types: */
/* The database procedures: */
/* enumeratedDaysfromTo */

create or replace type table_of_date_type as table  of date
/
CREATE OR REPLACE function enumeratedDaysfromTo(dateFrom in date,DateTo in date) return table_of_date_type
DETERMINISTIC
as
  l_data          table_of_date_type := table_of_date_type();
  i date := dateFrom;
begin
  loop
      exit when i > dateTo;                   
        l_data.extend;
        l_data(l_data.count) := i;
        i := i + 1;
    end loop;
    return l_data;
end;
/

/* The database initialization: */

