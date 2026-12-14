--
/* Script for database version 035 -  */
/* generated 2026.03.18 14:35 by Oleg Erjomin */
SET ANSI_PADDING OFF; /* to prevent MSSQLServer from appending spaces to columns */

/* wwVersion*/
if exists (select * from dbo.sysobjects where id = object_id('wwVersion'))
EXEC sp_executesql N'sp_rename ''wwVersion'', ''wwVersion_034'''
print 'this block drops all indexes and constraints on wwVersion_034'
declare @command_wwVersion_034 as nvarchar(200);
declare dropCursor_wwVersion_034 cursor for select 'drop index wwVersion_034.' + name  from dbo.sysindexes where  id = object_id('wwVersion_034') union
    select 'alter table wwVersion_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwVersion_034');
open dropCursor_wwVersion_034;
fetch next from dropCursor_wwVersion_034 into @command_wwVersion_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwVersion_034;
  print  @command_wwVersion_034;
  fetch next from dropCursor_wwVersion_034 into @command_wwVersion_034;
end
close dropCursor_wwVersion_034;

if not exists (select * from dbo.sysobjects where id = object_id('wwVersion'))
create table wwVersion(
  versionStr     nvarchar(10) not null,
  dataVersion    int          constraint wwVersion_dataVersion_default default 0 not null
);

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwVersion') and minor_id=0)
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwVersion'

execute sp_addextendedproperty 'MS_Description', 'Leo:', 'user', dbo, 'table', 'wwVersion'



insert into wwVersion(versionStr,dataVersion) values('035',0);
insert into wwVersion(
  versionStr, dataVersion
  ) select
  versionStr, dataVersion
 from wwVersion_034;


PRINT 'verifying the copy of wwVersion'
declare @test_wwVersion numeric(10)
declare @test_wwVersion_034 numeric(10)
select @test_wwVersion = (Select count(*) from wwVersion)
select @test_wwVersion_034 = (Select count(*) from wwVersion_034)
IF @test_wwVersion = @test_wwVersion_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwVersion_034'', ''xwwVersion_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwVersion_034'


/* wwEntityModel*/
if exists (select * from dbo.sysobjects where id = object_id('wwEntityModel'))
EXEC sp_executesql N'sp_rename ''wwEntityModel'', ''wwEntityModel_034'''
print 'this block drops all indexes and constraints on wwEntityModel_034'
declare @command_wwEntityModel_034 as nvarchar(200);
declare dropCursor_wwEntityModel_034 cursor for select 'drop index wwEntityModel_034.' + name  from dbo.sysindexes where  id = object_id('wwEntityModel_034') union
    select 'alter table wwEntityModel_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwEntityModel_034');
open dropCursor_wwEntityModel_034;
fetch next from dropCursor_wwEntityModel_034 into @command_wwEntityModel_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwEntityModel_034;
  print  @command_wwEntityModel_034;
  fetch next from dropCursor_wwEntityModel_034 into @command_wwEntityModel_034;
end
close dropCursor_wwEntityModel_034;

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

-- [nullable]  / properties 
alter table wwEntityModel add constraint wwEntityModel_1_ref foreign key(updatedBy) references wwUsers(userId);

insert into wwEntityModel(
  dataSourceId, data, dateSaved, updatedBy
  ) select
  dataSourceId, data, dateSaved, updatedBy
 from wwEntityModel_034;


PRINT 'verifying the copy of wwEntityModel'
declare @test_wwEntityModel numeric(10)
declare @test_wwEntityModel_034 numeric(10)
select @test_wwEntityModel = (Select count(*) from wwEntityModel)
select @test_wwEntityModel_034 = (Select count(*) from wwEntityModel_034)
IF @test_wwEntityModel = @test_wwEntityModel_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwEntityModel_034'', ''xwwEntityModel_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwEntityModel_034'


/* wwUsers*/
if exists (select * from dbo.sysobjects where id = object_id('wwUsers'))
EXEC sp_executesql N'sp_rename ''wwUsers'', ''wwUsers_034'''
print 'this block drops all indexes and constraints on wwUsers_034'
declare @command_wwUsers_034 as nvarchar(200);
declare dropCursor_wwUsers_034 cursor for select 'drop index wwUsers_034.' + name  from dbo.sysindexes where  id = object_id('wwUsers_034') union
    select 'alter table wwUsers_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwUsers_034');
open dropCursor_wwUsers_034;
fetch next from dropCursor_wwUsers_034 into @command_wwUsers_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwUsers_034;
  print  @command_wwUsers_034;
  fetch next from dropCursor_wwUsers_034 into @command_wwUsers_034;
end
close dropCursor_wwUsers_034;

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

insert into wwUsers(
  userId, loweredLogin, displayName, loweredEmail, password, isActive, 
  isLockedOut, createDate, lastLoginDate, lastPasswordChangeDate, lastLockoutDate, failedPasswordAttemptCount, 
  timeStampPWReset, tokenForPWReset, lastAccessDate, objectGUID, algorithm
  ) select
  userId, rtrim(cast(loweredLogin as nvarchar(100))), rtrim(cast(displayName as nvarchar(100))), rtrim(cast(loweredEmail as nvarchar(100))), rtrim(cast(password as nvarchar(255))), isActive, 
  isLockedOut, createDate, lastLoginDate, lastPasswordChangeDate, lastLockoutDate, failedPasswordAttemptCount, 
  timeStampPWReset, rtrim(cast(tokenForPWReset as nvarchar(100))), lastAccessDate, rtrim(cast(objectGUID as nvarchar(36))), algorithm
 from wwUsers_034;


PRINT 'verifying the copy of wwUsers'
declare @test_wwUsers numeric(10)
declare @test_wwUsers_034 numeric(10)
select @test_wwUsers = (Select count(*) from wwUsers)
select @test_wwUsers_034 = (Select count(*) from wwUsers_034)
IF @test_wwUsers = @test_wwUsers_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwUsers_034'', ''xwwUsers_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwUsers_034'


/* wwTheme*/
if exists (select * from dbo.sysobjects where id = object_id('wwTheme'))
EXEC sp_executesql N'sp_rename ''wwTheme'', ''wwTheme_034'''
print 'this block drops all indexes and constraints on wwTheme_034'
declare @command_wwTheme_034 as nvarchar(200);
declare dropCursor_wwTheme_034 cursor for select 'drop index wwTheme_034.' + name  from dbo.sysindexes where  id = object_id('wwTheme_034') union
    select 'alter table wwTheme_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwTheme_034');
open dropCursor_wwTheme_034;
fetch next from dropCursor_wwTheme_034 into @command_wwTheme_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwTheme_034;
  print  @command_wwTheme_034;
  fetch next from dropCursor_wwTheme_034 into @command_wwTheme_034;
end
close dropCursor_wwTheme_034;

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

-- [nullable]  / properties 
alter table wwTheme add constraint wwTheme_1_ref foreign key(updatedBy) references wwUsers(userId);

insert into wwTheme(
  id, name, data, whenUpdated, updatedBy
  ) select
  id, rtrim(cast(name as nvarchar(100))), data, whenUpdated, updatedBy
 from wwTheme_034;


PRINT 'verifying the copy of wwTheme'
declare @test_wwTheme numeric(10)
declare @test_wwTheme_034 numeric(10)
select @test_wwTheme = (Select count(*) from wwTheme)
select @test_wwTheme_034 = (Select count(*) from wwTheme_034)
IF @test_wwTheme = @test_wwTheme_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwTheme_034'', ''xwwTheme_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwTheme_034'


/* wwUserGroups*/
if exists (select * from dbo.sysobjects where id = object_id('wwUserGroups'))
EXEC sp_executesql N'sp_rename ''wwUserGroups'', ''wwUserGroups_034'''
print 'this block drops all indexes and constraints on wwUserGroups_034'
declare @command_wwUserGroups_034 as nvarchar(200);
declare dropCursor_wwUserGroups_034 cursor for select 'drop index wwUserGroups_034.' + name  from dbo.sysindexes where  id = object_id('wwUserGroups_034') union
    select 'alter table wwUserGroups_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwUserGroups_034');
open dropCursor_wwUserGroups_034;
fetch next from dropCursor_wwUserGroups_034 into @command_wwUserGroups_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwUserGroups_034;
  print  @command_wwUserGroups_034;
  fetch next from dropCursor_wwUserGroups_034 into @command_wwUserGroups_034;
end
close dropCursor_wwUserGroups_034;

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

alter table wwUserGroups add constraint wwUserGroups_1_ref foreign key(owner) references wwUsers(userId);

insert into wwUserGroups(
  id, owner, name, description
  ) select
  id, owner, rtrim(cast(name as nvarchar(100))), rtrim(cast(description as nvarchar(255)))
 from wwUserGroups_034;


PRINT 'verifying the copy of wwUserGroups'
declare @test_wwUserGroups numeric(10)
declare @test_wwUserGroups_034 numeric(10)
select @test_wwUserGroups = (Select count(*) from wwUserGroups)
select @test_wwUserGroups_034 = (Select count(*) from wwUserGroups_034)
IF @test_wwUserGroups = @test_wwUserGroups_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwUserGroups_034'', ''xwwUserGroups_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwUserGroups_034'


/* wwUserGroupMembers*/
if exists (select * from dbo.sysobjects where id = object_id('wwUserGroupMembers'))
EXEC sp_executesql N'sp_rename ''wwUserGroupMembers'', ''wwUserGroupMembers_034'''
print 'this block drops all indexes and constraints on wwUserGroupMembers_034'
declare @command_wwUserGroupMembers_034 as nvarchar(200);
declare dropCursor_wwUserGroupMembers_034 cursor for select 'drop index wwUserGroupMembers_034.' + name  from dbo.sysindexes where  id = object_id('wwUserGroupMembers_034') union
    select 'alter table wwUserGroupMembers_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwUserGroupMembers_034');
open dropCursor_wwUserGroupMembers_034;
fetch next from dropCursor_wwUserGroupMembers_034 into @command_wwUserGroupMembers_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwUserGroupMembers_034;
  print  @command_wwUserGroupMembers_034;
  fetch next from dropCursor_wwUserGroupMembers_034 into @command_wwUserGroupMembers_034;
end
close dropCursor_wwUserGroupMembers_034;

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

alter table wwUserGroupMembers add constraint wwUserGroupMembers_1_ref foreign key(groupId) references wwUserGroups(id);

insert into wwUserGroupMembers(
  groupId, groupOrUserID
  ) select
  groupId, groupOrUserID
 from wwUserGroupMembers_034;


PRINT 'verifying the copy of wwUserGroupMembers'
declare @test_wwUserGroupMembers numeric(10)
declare @test_wwUserGroupMembers_034 numeric(10)
select @test_wwUserGroupMembers = (Select count(*) from wwUserGroupMembers)
select @test_wwUserGroupMembers_034 = (Select count(*) from wwUserGroupMembers_034)
IF @test_wwUserGroupMembers = @test_wwUserGroupMembers_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwUserGroupMembers_034'', ''xwwUserGroupMembers_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwUserGroupMembers_034'


/* wwDirPermissionsDef*/
if exists (select * from dbo.sysobjects where id = object_id('wwDirPermissionsDef'))
EXEC sp_executesql N'sp_rename ''wwDirPermissionsDef'', ''wwDirPermissionsDef_034'''
print 'this block drops all indexes and constraints on wwDirPermissionsDef_034'
declare @command_wwDirPermissionsDef_034 as nvarchar(200);
declare dropCursor_wwDirPermissionsDef_034 cursor for select 'drop index wwDirPermissionsDef_034.' + name  from dbo.sysindexes where  id = object_id('wwDirPermissionsDef_034') union
    select 'alter table wwDirPermissionsDef_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwDirPermissionsDef_034');
open dropCursor_wwDirPermissionsDef_034;
fetch next from dropCursor_wwDirPermissionsDef_034 into @command_wwDirPermissionsDef_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwDirPermissionsDef_034;
  print  @command_wwDirPermissionsDef_034;
  fetch next from dropCursor_wwDirPermissionsDef_034 into @command_wwDirPermissionsDef_034;
end
close dropCursor_wwDirPermissionsDef_034;

if not exists (select * from dbo.sysobjects where id = object_id('wwDirPermissionsDef'))
create table wwDirPermissionsDef(
  id             int          not null,
  description    nvarchar(20) not null,
 constraint pk_wwDirPermissionsDef
        primary key (id)  /* defined as databasekey */ );


insert into wwDirPermissionsDef(
  id, description
  ) select
  id, rtrim(cast(description as nvarchar(20)))
 from wwDirPermissionsDef_034;


PRINT 'verifying the copy of wwDirPermissionsDef'
declare @test_wwDirPermissionsDef numeric(10)
declare @test_wwDirPermissionsDef_034 numeric(10)
select @test_wwDirPermissionsDef = (Select count(*) from wwDirPermissionsDef)
select @test_wwDirPermissionsDef_034 = (Select count(*) from wwDirPermissionsDef_034)
IF @test_wwDirPermissionsDef = @test_wwDirPermissionsDef_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwDirPermissionsDef_034'', ''xwwDirPermissionsDef_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwDirPermissionsDef_034'


/* wwDBTableCounters*/
if exists (select * from dbo.sysobjects where id = object_id('wwDBTableCounters'))
EXEC sp_executesql N'sp_rename ''wwDBTableCounters'', ''wwDBTableCounters_034'''
print 'this block drops all indexes and constraints on wwDBTableCounters_034'
declare @command_wwDBTableCounters_034 as nvarchar(200);
declare dropCursor_wwDBTableCounters_034 cursor for select 'drop index wwDBTableCounters_034.' + name  from dbo.sysindexes where  id = object_id('wwDBTableCounters_034') union
    select 'alter table wwDBTableCounters_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwDBTableCounters_034');
open dropCursor_wwDBTableCounters_034;
fetch next from dropCursor_wwDBTableCounters_034 into @command_wwDBTableCounters_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwDBTableCounters_034;
  print  @command_wwDBTableCounters_034;
  fetch next from dropCursor_wwDBTableCounters_034 into @command_wwDBTableCounters_034;
end
close dropCursor_wwDBTableCounters_034;

if not exists (select * from dbo.sysobjects where id = object_id('wwDBTableCounters'))
create table wwDBTableCounters(
  TableName      nvarchar(30) not null,
  counter        int          not null,
 constraint pk_wwDBTableCounters
        primary key (TableName)  /* defined as databasekey */ );


insert into wwDBTableCounters(
  TableName, counter
  ) select
  rtrim(cast(TableName as nvarchar(30))), counter
 from wwDBTableCounters_034;


PRINT 'verifying the copy of wwDBTableCounters'
declare @test_wwDBTableCounters numeric(10)
declare @test_wwDBTableCounters_034 numeric(10)
select @test_wwDBTableCounters = (Select count(*) from wwDBTableCounters)
select @test_wwDBTableCounters_034 = (Select count(*) from wwDBTableCounters_034)
IF @test_wwDBTableCounters = @test_wwDBTableCounters_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwDBTableCounters_034'', ''xwwDBTableCounters_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwDBTableCounters_034'


/* wwRoles*/
if exists (select * from dbo.sysobjects where id = object_id('wwRoles'))
EXEC sp_executesql N'sp_rename ''wwRoles'', ''wwRoles_034'''
print 'this block drops all indexes and constraints on wwRoles_034'
declare @command_wwRoles_034 as nvarchar(200);
declare dropCursor_wwRoles_034 cursor for select 'drop index wwRoles_034.' + name  from dbo.sysindexes where  id = object_id('wwRoles_034') union
    select 'alter table wwRoles_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwRoles_034');
open dropCursor_wwRoles_034;
fetch next from dropCursor_wwRoles_034 into @command_wwRoles_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwRoles_034;
  print  @command_wwRoles_034;
  fetch next from dropCursor_wwRoles_034 into @command_wwRoles_034;
end
close dropCursor_wwRoles_034;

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

insert into wwRoles(
  id, name, permissions
  ) select
  id, rtrim(cast(name as nvarchar(100))), permissions
 from wwRoles_034;


PRINT 'verifying the copy of wwRoles'
declare @test_wwRoles numeric(10)
declare @test_wwRoles_034 numeric(10)
select @test_wwRoles = (Select count(*) from wwRoles)
select @test_wwRoles_034 = (Select count(*) from wwRoles_034)
IF @test_wwRoles = @test_wwRoles_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwRoles_034'', ''xwwRoles_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwRoles_034'


/* wwDirPermissions*/
if exists (select * from dbo.sysobjects where id = object_id('wwDirPermissions'))
EXEC sp_executesql N'sp_rename ''wwDirPermissions'', ''wwDirPermissions_034'''
print 'this block drops all indexes and constraints on wwDirPermissions_034'
declare @command_wwDirPermissions_034 as nvarchar(200);
declare dropCursor_wwDirPermissions_034 cursor for select 'drop index wwDirPermissions_034.' + name  from dbo.sysindexes where  id = object_id('wwDirPermissions_034') union
    select 'alter table wwDirPermissions_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwDirPermissions_034');
open dropCursor_wwDirPermissions_034;
fetch next from dropCursor_wwDirPermissions_034 into @command_wwDirPermissions_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwDirPermissions_034;
  print  @command_wwDirPermissions_034;
  fetch next from dropCursor_wwDirPermissions_034 into @command_wwDirPermissions_034;
end
close dropCursor_wwDirPermissions_034;

if not exists (select * from dbo.sysobjects where id = object_id('wwDirPermissions'))
create table wwDirPermissions(
  userID         int          not null,
  dirID          int          not null,
  permissionsAdded int          not null,
  permissionsDenied int          not null,
 constraint pk_wwDirPermissions
        primary key (userID, dirID)  /* defined as databasekey */ );


insert into wwDirPermissions(
  userID, dirID, permissionsAdded, permissionsDenied
  ) select
  userID, dirID, permissionsAdded, permissionsDenied
 from wwDirPermissions_034;


PRINT 'verifying the copy of wwDirPermissions'
declare @test_wwDirPermissions numeric(10)
declare @test_wwDirPermissions_034 numeric(10)
select @test_wwDirPermissions = (Select count(*) from wwDirPermissions)
select @test_wwDirPermissions_034 = (Select count(*) from wwDirPermissions_034)
IF @test_wwDirPermissions = @test_wwDirPermissions_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwDirPermissions_034'', ''xwwDirPermissions_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwDirPermissions_034'


/* wwUserTokenStore*/
if exists (select * from dbo.sysobjects where id = object_id('wwUserTokenStore'))
EXEC sp_executesql N'sp_rename ''wwUserTokenStore'', ''wwUserTokenStore_034'''
print 'this block drops all indexes and constraints on wwUserTokenStore_034'
declare @command_wwUserTokenStore_034 as nvarchar(200);
declare dropCursor_wwUserTokenStore_034 cursor for select 'drop index wwUserTokenStore_034.' + name  from dbo.sysindexes where  id = object_id('wwUserTokenStore_034') union
    select 'alter table wwUserTokenStore_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwUserTokenStore_034');
open dropCursor_wwUserTokenStore_034;
fetch next from dropCursor_wwUserTokenStore_034 into @command_wwUserTokenStore_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwUserTokenStore_034;
  print  @command_wwUserTokenStore_034;
  fetch next from dropCursor_wwUserTokenStore_034 into @command_wwUserTokenStore_034;
end
close dropCursor_wwUserTokenStore_034;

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

alter table wwUserTokenStore add constraint wwUserTokenStore_1_ref foreign key(userID) references wwUsers(userId);

insert into wwUserTokenStore(
  userToken, lastUsed, userID
  ) select
  rtrim(cast(userToken as nvarchar(22))), lastUsed, userID
 from wwUserTokenStore_034;


PRINT 'verifying the copy of wwUserTokenStore'
declare @test_wwUserTokenStore numeric(10)
declare @test_wwUserTokenStore_034 numeric(10)
select @test_wwUserTokenStore = (Select count(*) from wwUserTokenStore)
select @test_wwUserTokenStore_034 = (Select count(*) from wwUserTokenStore_034)
IF @test_wwUserTokenStore = @test_wwUserTokenStore_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwUserTokenStore_034'', ''xwwUserTokenStore_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwUserTokenStore_034'


/* wwStateStorage*/
if exists (select * from dbo.sysobjects where id = object_id('wwStateStorage'))
EXEC sp_executesql N'sp_rename ''wwStateStorage'', ''wwStateStorage_034'''
print 'this block drops all indexes and constraints on wwStateStorage_034'
declare @command_wwStateStorage_034 as nvarchar(200);
declare dropCursor_wwStateStorage_034 cursor for select 'drop index wwStateStorage_034.' + name  from dbo.sysindexes where  id = object_id('wwStateStorage_034') union
    select 'alter table wwStateStorage_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwStateStorage_034');
open dropCursor_wwStateStorage_034;
fetch next from dropCursor_wwStateStorage_034 into @command_wwStateStorage_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwStateStorage_034;
  print  @command_wwStateStorage_034;
  fetch next from dropCursor_wwStateStorage_034 into @command_wwStateStorage_034;
end
close dropCursor_wwStateStorage_034;

if not exists (select * from dbo.sysobjects where id = object_id('wwStateStorage'))
create table wwStateStorage(
  id             int          identity(1,1)  not null,
  data           nvarchar(max) not null,
  dateReferred   datetime     null,
 constraint pk_wwStateStorage
        primary key (id)  /* defined as databasekey */ );


insert into wwStateStorage(
  id, data, dateReferred
  ) select
  id, data, dateReferred
 from wwStateStorage_034;


PRINT 'verifying the copy of wwStateStorage'
declare @test_wwStateStorage numeric(10)
declare @test_wwStateStorage_034 numeric(10)
select @test_wwStateStorage = (Select count(*) from wwStateStorage)
select @test_wwStateStorage_034 = (Select count(*) from wwStateStorage_034)
IF @test_wwStateStorage = @test_wwStateStorage_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwStateStorage_034'', ''xwwStateStorage_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwStateStorage_034'


/* wwDirTree*/
if exists (select * from dbo.sysobjects where id = object_id('wwDirTree'))
EXEC sp_executesql N'sp_rename ''wwDirTree'', ''wwDirTree_034'''
print 'this block drops all indexes and constraints on wwDirTree_034'
declare @command_wwDirTree_034 as nvarchar(200);
declare dropCursor_wwDirTree_034 cursor for select 'drop index wwDirTree_034.' + name  from dbo.sysindexes where  id = object_id('wwDirTree_034') union
    select 'alter table wwDirTree_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwDirTree_034');
open dropCursor_wwDirTree_034;
fetch next from dropCursor_wwDirTree_034 into @command_wwDirTree_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwDirTree_034;
  print  @command_wwDirTree_034;
  fetch next from dropCursor_wwDirTree_034 into @command_wwDirTree_034;
end
close dropCursor_wwDirTree_034;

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

alter table wwDirTree add constraint wwDirTree_1_ref foreign key(owner) references wwUsers(userId);

insert into wwDirTree(
  dirID, name, parent, owner
  ) select
  dirID, rtrim(cast(name as nvarchar(100))), parent, owner
 from wwDirTree_034;


PRINT 'verifying the copy of wwDirTree'
declare @test_wwDirTree numeric(10)
declare @test_wwDirTree_034 numeric(10)
select @test_wwDirTree = (Select count(*) from wwDirTree)
select @test_wwDirTree_034 = (Select count(*) from wwDirTree_034)
IF @test_wwDirTree = @test_wwDirTree_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwDirTree_034'', ''xwwDirTree_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwDirTree_034'


/* wwWorkspaces*/
if exists (select * from dbo.sysobjects where id = object_id('wwWorkspaces'))
EXEC sp_executesql N'sp_rename ''wwWorkspaces'', ''wwWorkspaces_034'''
print 'this block drops all indexes and constraints on wwWorkspaces_034'
declare @command_wwWorkspaces_034 as nvarchar(200);
declare dropCursor_wwWorkspaces_034 cursor for select 'drop index wwWorkspaces_034.' + name  from dbo.sysindexes where  id = object_id('wwWorkspaces_034') union
    select 'alter table wwWorkspaces_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwWorkspaces_034');
open dropCursor_wwWorkspaces_034;
fetch next from dropCursor_wwWorkspaces_034 into @command_wwWorkspaces_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwWorkspaces_034;
  print  @command_wwWorkspaces_034;
  fetch next from dropCursor_wwWorkspaces_034 into @command_wwWorkspaces_034;
end
close dropCursor_wwWorkspaces_034;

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

alter table wwWorkspaces add constraint wwWorkspaces_1_ref foreign key(dirID) references wwDirTree(dirId);
alter table wwWorkspaces add constraint wwWorkspaces_2_ref foreign key(owner) references wwUsers(userId);
-- [nullable]  / properties 
alter table wwWorkspaces add constraint wwWorkspaces_3_ref foreign key(updatedBy) references wwUsers(userId);

insert into wwWorkspaces(
  wSID, dirID, name, data, owner, dateCreated, 
  dateUpdated, updatedBy, idguid
  ) select
  wSID, dirID, rtrim(cast(name as nvarchar(100))), data, owner, dateCreated, 
  dateUpdated, updatedBy, rtrim(cast(idguid as nvarchar(36)))
 from wwWorkspaces_034;


PRINT 'verifying the copy of wwWorkspaces'
declare @test_wwWorkspaces numeric(10)
declare @test_wwWorkspaces_034 numeric(10)
select @test_wwWorkspaces = (Select count(*) from wwWorkspaces)
select @test_wwWorkspaces_034 = (Select count(*) from wwWorkspaces_034)
IF @test_wwWorkspaces = @test_wwWorkspaces_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwWorkspaces_034'', ''xwwWorkspaces_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwWorkspaces_034'


/* wwWorkSpaceFavorites*/
if exists (select * from dbo.sysobjects where id = object_id('wwWorkSpaceFavorites'))
EXEC sp_executesql N'sp_rename ''wwWorkSpaceFavorites'', ''wwWorkSpaceFavorites_034'''
print 'this block drops all indexes and constraints on wwWorkSpaceFavorites_034'
declare @command_wwWorkSpaceFavorites_034 as nvarchar(200);
declare dropCursor_wwWorkSpaceFavorites_034 cursor for select 'drop index wwWorkSpaceFavorites_034.' + name  from dbo.sysindexes where  id = object_id('wwWorkSpaceFavorites_034') union
    select 'alter table wwWorkSpaceFavorites_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwWorkSpaceFavorites_034');
open dropCursor_wwWorkSpaceFavorites_034;
fetch next from dropCursor_wwWorkSpaceFavorites_034 into @command_wwWorkSpaceFavorites_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwWorkSpaceFavorites_034;
  print  @command_wwWorkSpaceFavorites_034;
  fetch next from dropCursor_wwWorkSpaceFavorites_034 into @command_wwWorkSpaceFavorites_034;
end
close dropCursor_wwWorkSpaceFavorites_034;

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

alter table wwWorkSpaceFavorites add constraint wwWorkSpaceFavorites_1_ref foreign key(userID) references wwUsers(userId);
alter table wwWorkSpaceFavorites add constraint wwWorkSpaceFavorites_2_ref foreign key(wSID) references wwWorkspaces(WSID);

insert into wwWorkSpaceFavorites(
  userID, wSID, name
  ) select
  userID, wSID, rtrim(cast(name as nvarchar(100)))
 from wwWorkSpaceFavorites_034;


PRINT 'verifying the copy of wwWorkSpaceFavorites'
declare @test_wwWorkSpaceFavorites numeric(10)
declare @test_wwWorkSpaceFavorites_034 numeric(10)
select @test_wwWorkSpaceFavorites = (Select count(*) from wwWorkSpaceFavorites)
select @test_wwWorkSpaceFavorites_034 = (Select count(*) from wwWorkSpaceFavorites_034)
IF @test_wwWorkSpaceFavorites = @test_wwWorkSpaceFavorites_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwWorkSpaceFavorites_034'', ''xwwWorkSpaceFavorites_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwWorkSpaceFavorites_034'


/* wwWorkSpaceHomeDir*/
if exists (select * from dbo.sysobjects where id = object_id('wwWorkSpaceHomeDir'))
EXEC sp_executesql N'sp_rename ''wwWorkSpaceHomeDir'', ''wwWorkSpaceHomeDir_034'''
print 'this block drops all indexes and constraints on wwWorkSpaceHomeDir_034'
declare @command_wwWorkSpaceHomeDir_034 as nvarchar(200);
declare dropCursor_wwWorkSpaceHomeDir_034 cursor for select 'drop index wwWorkSpaceHomeDir_034.' + name  from dbo.sysindexes where  id = object_id('wwWorkSpaceHomeDir_034') union
    select 'alter table wwWorkSpaceHomeDir_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwWorkSpaceHomeDir_034');
open dropCursor_wwWorkSpaceHomeDir_034;
fetch next from dropCursor_wwWorkSpaceHomeDir_034 into @command_wwWorkSpaceHomeDir_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwWorkSpaceHomeDir_034;
  print  @command_wwWorkSpaceHomeDir_034;
  fetch next from dropCursor_wwWorkSpaceHomeDir_034 into @command_wwWorkSpaceHomeDir_034;
end
close dropCursor_wwWorkSpaceHomeDir_034;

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

alter table wwWorkSpaceHomeDir add constraint wwWorkSpaceHomeDir_1_ref foreign key(userID) references wwUsers(userId);
alter table wwWorkSpaceHomeDir add constraint wwWorkSpaceHomeDir_2_ref foreign key(dirID) references wwDirTree(dirId);

insert into wwWorkSpaceHomeDir(
  userID, dirID
  ) select
  userID, dirID
 from wwWorkSpaceHomeDir_034;


PRINT 'verifying the copy of wwWorkSpaceHomeDir'
declare @test_wwWorkSpaceHomeDir numeric(10)
declare @test_wwWorkSpaceHomeDir_034 numeric(10)
select @test_wwWorkSpaceHomeDir = (Select count(*) from wwWorkSpaceHomeDir)
select @test_wwWorkSpaceHomeDir_034 = (Select count(*) from wwWorkSpaceHomeDir_034)
IF @test_wwWorkSpaceHomeDir = @test_wwWorkSpaceHomeDir_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwWorkSpaceHomeDir_034'', ''xwwWorkSpaceHomeDir_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwWorkSpaceHomeDir_034'


/* wwWorkSpaceRecent*/
if exists (select * from dbo.sysobjects where id = object_id('wwWorkSpaceRecent'))
EXEC sp_executesql N'sp_rename ''wwWorkSpaceRecent'', ''wwWorkSpaceRecent_034'''
print 'this block drops all indexes and constraints on wwWorkSpaceRecent_034'
declare @command_wwWorkSpaceRecent_034 as nvarchar(200);
declare dropCursor_wwWorkSpaceRecent_034 cursor for select 'drop index wwWorkSpaceRecent_034.' + name  from dbo.sysindexes where  id = object_id('wwWorkSpaceRecent_034') union
    select 'alter table wwWorkSpaceRecent_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwWorkSpaceRecent_034');
open dropCursor_wwWorkSpaceRecent_034;
fetch next from dropCursor_wwWorkSpaceRecent_034 into @command_wwWorkSpaceRecent_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwWorkSpaceRecent_034;
  print  @command_wwWorkSpaceRecent_034;
  fetch next from dropCursor_wwWorkSpaceRecent_034 into @command_wwWorkSpaceRecent_034;
end
close dropCursor_wwWorkSpaceRecent_034;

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

alter table wwWorkSpaceRecent add constraint wwWorkSpaceRecent_1_ref foreign key(userID) references wwUsers(userId);
alter table wwWorkSpaceRecent add constraint wwWorkSpaceRecent_2_ref foreign key(wSID) references wwWorkspaces(WSID);

insert into wwWorkSpaceRecent(
  userID, wSID, timeAccessed
  ) select
  userID, wSID, timeAccessed
 from wwWorkSpaceRecent_034;


PRINT 'verifying the copy of wwWorkSpaceRecent'
declare @test_wwWorkSpaceRecent numeric(10)
declare @test_wwWorkSpaceRecent_034 numeric(10)
select @test_wwWorkSpaceRecent = (Select count(*) from wwWorkSpaceRecent)
select @test_wwWorkSpaceRecent_034 = (Select count(*) from wwWorkSpaceRecent_034)
IF @test_wwWorkSpaceRecent = @test_wwWorkSpaceRecent_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwWorkSpaceRecent_034'', ''xwwWorkSpaceRecent_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwWorkSpaceRecent_034'


/* wwWidgetTemplates*/
if exists (select * from dbo.sysobjects where id = object_id('wwWidgetTemplates'))
EXEC sp_executesql N'sp_rename ''wwWidgetTemplates'', ''wwWidgetTemplates_034'''
print 'this block drops all indexes and constraints on wwWidgetTemplates_034'
declare @command_wwWidgetTemplates_034 as nvarchar(200);
declare dropCursor_wwWidgetTemplates_034 cursor for select 'drop index wwWidgetTemplates_034.' + name  from dbo.sysindexes where  id = object_id('wwWidgetTemplates_034') union
    select 'alter table wwWidgetTemplates_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwWidgetTemplates_034');
open dropCursor_wwWidgetTemplates_034;
fetch next from dropCursor_wwWidgetTemplates_034 into @command_wwWidgetTemplates_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwWidgetTemplates_034;
  print  @command_wwWidgetTemplates_034;
  fetch next from dropCursor_wwWidgetTemplates_034 into @command_wwWidgetTemplates_034;
end
close dropCursor_wwWidgetTemplates_034;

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

alter table wwWidgetTemplates add constraint wwWidgetTemplates_1_ref foreign key(dirID) references wwDirTree(dirId);
alter table wwWidgetTemplates add constraint wwWidgetTemplates_2_ref foreign key(owner) references wwUsers(userId);

insert into wwWidgetTemplates(
  wTId, dirID, name, data, owner
  ) select
  wTId, dirID, rtrim(cast(name as nvarchar(100))), data, owner
 from wwWidgetTemplates_034;


PRINT 'verifying the copy of wwWidgetTemplates'
declare @test_wwWidgetTemplates numeric(10)
declare @test_wwWidgetTemplates_034 numeric(10)
select @test_wwWidgetTemplates = (Select count(*) from wwWidgetTemplates)
select @test_wwWidgetTemplates_034 = (Select count(*) from wwWidgetTemplates_034)
IF @test_wwWidgetTemplates = @test_wwWidgetTemplates_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwWidgetTemplates_034'', ''xwwWidgetTemplates_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwWidgetTemplates_034'


/* wwImages*/
if exists (select * from dbo.sysobjects where id = object_id('wwImages'))
EXEC sp_executesql N'sp_rename ''wwImages'', ''wwImages_034'''
print 'this block drops all indexes and constraints on wwImages_034'
declare @command_wwImages_034 as nvarchar(200);
declare dropCursor_wwImages_034 cursor for select 'drop index wwImages_034.' + name  from dbo.sysindexes where  id = object_id('wwImages_034') union
    select 'alter table wwImages_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwImages_034');
open dropCursor_wwImages_034;
fetch next from dropCursor_wwImages_034 into @command_wwImages_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwImages_034;
  print  @command_wwImages_034;
  fetch next from dropCursor_wwImages_034 into @command_wwImages_034;
end
close dropCursor_wwImages_034;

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

insert into wwImages(
  id, name, prefix, mime, image
  ) select
  id, rtrim(cast(name as nvarchar(255))), rtrim(cast(prefix as nvarchar(1024))), rtrim(cast(mime as nvarchar(50))), image
 from wwImages_034;


PRINT 'verifying the copy of wwImages'
declare @test_wwImages numeric(10)
declare @test_wwImages_034 numeric(10)
select @test_wwImages = (Select count(*) from wwImages)
select @test_wwImages_034 = (Select count(*) from wwImages_034)
IF @test_wwImages = @test_wwImages_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwImages_034'', ''xwwImages_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwImages_034'


/* wwAppSettings*/
if exists (select * from dbo.sysobjects where id = object_id('wwAppSettings'))
EXEC sp_executesql N'sp_rename ''wwAppSettings'', ''wwAppSettings_034'''
print 'this block drops all indexes and constraints on wwAppSettings_034'
declare @command_wwAppSettings_034 as nvarchar(200);
declare dropCursor_wwAppSettings_034 cursor for select 'drop index wwAppSettings_034.' + name  from dbo.sysindexes where  id = object_id('wwAppSettings_034') union
    select 'alter table wwAppSettings_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwAppSettings_034');
open dropCursor_wwAppSettings_034;
fetch next from dropCursor_wwAppSettings_034 into @command_wwAppSettings_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwAppSettings_034;
  print  @command_wwAppSettings_034;
  fetch next from dropCursor_wwAppSettings_034 into @command_wwAppSettings_034;
end
close dropCursor_wwAppSettings_034;

if not exists (select * from dbo.sysobjects where id = object_id('wwAppSettings'))
create table wwAppSettings(
  name           nvarchar(100) not null,
  JSONValue      nvarchar(max) not null,
  EnvVarName     nvarchar(255) null
);


insert into wwAppSettings(
  name, JSONValue, EnvVarName
  ) select
  rtrim(cast(name as nvarchar(100))), JSONValue, rtrim(cast(EnvVarName as nvarchar(255)))
 from wwAppSettings_034;


PRINT 'verifying the copy of wwAppSettings'
declare @test_wwAppSettings numeric(10)
declare @test_wwAppSettings_034 numeric(10)
select @test_wwAppSettings = (Select count(*) from wwAppSettings)
select @test_wwAppSettings_034 = (Select count(*) from wwAppSettings_034)
IF @test_wwAppSettings = @test_wwAppSettings_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwAppSettings_034'', ''xwwAppSettings_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwAppSettings_034'


/* wwAppPermissions*/
if exists (select * from dbo.sysobjects where id = object_id('wwAppPermissions'))
EXEC sp_executesql N'sp_rename ''wwAppPermissions'', ''wwAppPermissions_034'''
print 'this block drops all indexes and constraints on wwAppPermissions_034'
declare @command_wwAppPermissions_034 as nvarchar(200);
declare dropCursor_wwAppPermissions_034 cursor for select 'drop index wwAppPermissions_034.' + name  from dbo.sysindexes where  id = object_id('wwAppPermissions_034') union
    select 'alter table wwAppPermissions_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwAppPermissions_034');
open dropCursor_wwAppPermissions_034;
fetch next from dropCursor_wwAppPermissions_034 into @command_wwAppPermissions_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwAppPermissions_034;
  print  @command_wwAppPermissions_034;
  fetch next from dropCursor_wwAppPermissions_034 into @command_wwAppPermissions_034;
end
close dropCursor_wwAppPermissions_034;

if not exists (select * from dbo.sysobjects where id = object_id('wwAppPermissions'))
create table wwAppPermissions(
  groupOrUserID  int          not null,
  permissionId   int          not null,
 constraint pk_wwAppPermissions
        primary key (groupOrUserID, permissionId)  /* defined as databasekey */ );


insert into wwAppPermissions(
  groupOrUserID, permissionId
  ) select
  groupOrUserID, permissionId
 from wwAppPermissions_034;


PRINT 'verifying the copy of wwAppPermissions'
declare @test_wwAppPermissions numeric(10)
declare @test_wwAppPermissions_034 numeric(10)
select @test_wwAppPermissions = (Select count(*) from wwAppPermissions)
select @test_wwAppPermissions_034 = (Select count(*) from wwAppPermissions_034)
IF @test_wwAppPermissions = @test_wwAppPermissions_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwAppPermissions_034'', ''xwwAppPermissions_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwAppPermissions_034'


/* wwDataPermissions*/
if exists (select * from dbo.sysobjects where id = object_id('wwDataPermissions'))
EXEC sp_executesql N'sp_rename ''wwDataPermissions'', ''wwDataPermissions_034'''
print 'this block drops all indexes and constraints on wwDataPermissions_034'
declare @command_wwDataPermissions_034 as nvarchar(200);
declare dropCursor_wwDataPermissions_034 cursor for select 'drop index wwDataPermissions_034.' + name  from dbo.sysindexes where  id = object_id('wwDataPermissions_034') union
    select 'alter table wwDataPermissions_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwDataPermissions_034');
open dropCursor_wwDataPermissions_034;
fetch next from dropCursor_wwDataPermissions_034 into @command_wwDataPermissions_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwDataPermissions_034;
  print  @command_wwDataPermissions_034;
  fetch next from dropCursor_wwDataPermissions_034 into @command_wwDataPermissions_034;
end
close dropCursor_wwDataPermissions_034;

if not exists (select * from dbo.sysobjects where id = object_id('wwDataPermissions'))
create table wwDataPermissions(
  dataPermissionID int          not null, /* foreign key to wwDataPermissionsDef.id */
  aql            nvarchar(max) null,
  userID         int          null
);

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwDataPermissions') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwDataPermissions') and name ='dataPermissionID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwDataPermissions','column','dataPermissionID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDataPermissionsDef.id', 'user', dbo, 'table', 'wwDataPermissions','column','dataPermissionID'

alter table wwDataPermissions add constraint wwDataPermissions_1_ref foreign key(dataPermissionID) references wwDataPermissionsDef(id);

insert into wwDataPermissions(
  dataPermissionID, aql, userID
  ) select
  dataPermissionID, aql, userID
 from wwDataPermissions_034;


PRINT 'verifying the copy of wwDataPermissions'
declare @test_wwDataPermissions numeric(10)
declare @test_wwDataPermissions_034 numeric(10)
select @test_wwDataPermissions = (Select count(*) from wwDataPermissions)
select @test_wwDataPermissions_034 = (Select count(*) from wwDataPermissions_034)
IF @test_wwDataPermissions = @test_wwDataPermissions_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwDataPermissions_034'', ''xwwDataPermissions_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwDataPermissions_034'


/* wwDataPermissionsDef*/
if exists (select * from dbo.sysobjects where id = object_id('wwDataPermissionsDef'))
EXEC sp_executesql N'sp_rename ''wwDataPermissionsDef'', ''wwDataPermissionsDef_034'''
print 'this block drops all indexes and constraints on wwDataPermissionsDef_034'
declare @command_wwDataPermissionsDef_034 as nvarchar(200);
declare dropCursor_wwDataPermissionsDef_034 cursor for select 'drop index wwDataPermissionsDef_034.' + name  from dbo.sysindexes where  id = object_id('wwDataPermissionsDef_034') union
    select 'alter table wwDataPermissionsDef_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwDataPermissionsDef_034');
open dropCursor_wwDataPermissionsDef_034;
fetch next from dropCursor_wwDataPermissionsDef_034 into @command_wwDataPermissionsDef_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwDataPermissionsDef_034;
  print  @command_wwDataPermissionsDef_034;
  fetch next from dropCursor_wwDataPermissionsDef_034 into @command_wwDataPermissionsDef_034;
end
close dropCursor_wwDataPermissionsDef_034;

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


insert into wwDataPermissionsDef(
  id, dataSourceId, entity, title, dataPermissions, dataFilter, 
  groupID
  ) select
  id, dataSourceId, rtrim(cast(entity as nvarchar(100))), rtrim(cast(title as nvarchar(100))), dataPermissions, dataFilter, 
  groupID
 from wwDataPermissionsDef_034;


PRINT 'verifying the copy of wwDataPermissionsDef'
declare @test_wwDataPermissionsDef numeric(10)
declare @test_wwDataPermissionsDef_034 numeric(10)
select @test_wwDataPermissionsDef = (Select count(*) from wwDataPermissionsDef)
select @test_wwDataPermissionsDef_034 = (Select count(*) from wwDataPermissionsDef_034)
IF @test_wwDataPermissionsDef = @test_wwDataPermissionsDef_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwDataPermissionsDef_034'', ''xwwDataPermissionsDef_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwDataPermissionsDef_034'


/* wwNewDevices*/
if exists (select * from dbo.sysobjects where id = object_id('wwNewDevices'))
EXEC sp_executesql N'sp_rename ''wwNewDevices'', ''wwNewDevices_034'''
print 'this block drops all indexes and constraints on wwNewDevices_034'
declare @command_wwNewDevices_034 as nvarchar(200);
declare dropCursor_wwNewDevices_034 cursor for select 'drop index wwNewDevices_034.' + name  from dbo.sysindexes where  id = object_id('wwNewDevices_034') union
    select 'alter table wwNewDevices_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwNewDevices_034');
open dropCursor_wwNewDevices_034;
fetch next from dropCursor_wwNewDevices_034 into @command_wwNewDevices_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwNewDevices_034;
  print  @command_wwNewDevices_034;
  fetch next from dropCursor_wwNewDevices_034 into @command_wwNewDevices_034;
end
close dropCursor_wwNewDevices_034;

if not exists (select * from dbo.sysobjects where id = object_id('wwNewDevices'))
create table wwNewDevices(
  Id             int          identity(1,1)  not null,
  UserID         int          not null,
  Fingerprint    nvarchar(max) not null,
  Time           datetime     not null,
  Token          nvarchar(max) null,
  DeviceName     nvarchar(max) not null,
  Approved       numeric(5,0) not null
);


insert into wwNewDevices(
  Id, UserID, Fingerprint, Time, Token, DeviceName, 
  Approved
  ) select
  Id, UserID, Fingerprint, Time, Token, DeviceName, 
  Approved
 from wwNewDevices_034;


PRINT 'verifying the copy of wwNewDevices'
declare @test_wwNewDevices numeric(10)
declare @test_wwNewDevices_034 numeric(10)
select @test_wwNewDevices = (Select count(*) from wwNewDevices)
select @test_wwNewDevices_034 = (Select count(*) from wwNewDevices_034)
IF @test_wwNewDevices = @test_wwNewDevices_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwNewDevices_034'', ''xwwNewDevices_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwNewDevices_034'


/* wwDataSources*/
if exists (select * from dbo.sysobjects where id = object_id('wwDataSources'))
EXEC sp_executesql N'sp_rename ''wwDataSources'', ''wwDataSources_034'''
print 'this block drops all indexes and constraints on wwDataSources_034'
declare @command_wwDataSources_034 as nvarchar(200);
declare dropCursor_wwDataSources_034 cursor for select 'drop index wwDataSources_034.' + name  from dbo.sysindexes where  id = object_id('wwDataSources_034') union
    select 'alter table wwDataSources_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwDataSources_034');
open dropCursor_wwDataSources_034;
fetch next from dropCursor_wwDataSources_034 into @command_wwDataSources_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwDataSources_034;
  print  @command_wwDataSources_034;
  fetch next from dropCursor_wwDataSources_034 into @command_wwDataSources_034;
end
close dropCursor_wwDataSources_034;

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

insert into wwDataSources(
  Id, Name, ConnectionString, TimeZone, analyzeOnStartup, serverType
  ) select
  Id, rtrim(cast(Name as nvarchar(100))), ConnectionString, TimeZone, analyzeOnStartup, serverType
 from wwDataSources_034;


PRINT 'verifying the copy of wwDataSources'
declare @test_wwDataSources numeric(10)
declare @test_wwDataSources_034 numeric(10)
select @test_wwDataSources = (Select count(*) from wwDataSources)
select @test_wwDataSources_034 = (Select count(*) from wwDataSources_034)
IF @test_wwDataSources = @test_wwDataSources_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwDataSources_034'', ''xwwDataSources_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwDataSources_034'


/* wwResource*/
if exists (select * from dbo.sysobjects where id = object_id('wwResource'))
EXEC sp_executesql N'sp_rename ''wwResource'', ''wwResource_034'''
print 'this block drops all indexes and constraints on wwResource_034'
declare @command_wwResource_034 as nvarchar(200);
declare dropCursor_wwResource_034 cursor for select 'drop index wwResource_034.' + name  from dbo.sysindexes where  id = object_id('wwResource_034') union
    select 'alter table wwResource_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwResource_034');
open dropCursor_wwResource_034;
fetch next from dropCursor_wwResource_034 into @command_wwResource_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwResource_034;
  print  @command_wwResource_034;
  fetch next from dropCursor_wwResource_034 into @command_wwResource_034;
end
close dropCursor_wwResource_034;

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

alter table wwResource add constraint wwResource_1_ref foreign key(dirId) references wwDirTree(dirid);

insert into wwResource(
  guid, dirId, Name, dateUpdated, MimeType, Data, 
  Thumbnail
  ) select
  rtrim(cast(guid as nvarchar(40))), dirId, rtrim(cast(Name as nvarchar(255))), dateUpdated, rtrim(cast(MimeType as nvarchar(100))), Data, 
  Thumbnail
 from wwResource_034;


PRINT 'verifying the copy of wwResource'
declare @test_wwResource numeric(10)
declare @test_wwResource_034 numeric(10)
select @test_wwResource = (Select count(*) from wwResource)
select @test_wwResource_034 = (Select count(*) from wwResource_034)
IF @test_wwResource = @test_wwResource_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwResource_034'', ''xwwResource_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwResource_034'


/* wwEntityModelDiagram*/
if exists (select * from dbo.sysobjects where id = object_id('wwEntityModelDiagram'))
EXEC sp_executesql N'sp_rename ''wwEntityModelDiagram'', ''wwEntityModelDiagram_034'''
print 'this block drops all indexes and constraints on wwEntityModelDiagram_034'
declare @command_wwEntityModelDiagram_034 as nvarchar(200);
declare dropCursor_wwEntityModelDiagram_034 cursor for select 'drop index wwEntityModelDiagram_034.' + name  from dbo.sysindexes where  id = object_id('wwEntityModelDiagram_034') union
    select 'alter table wwEntityModelDiagram_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwEntityModelDiagram_034');
open dropCursor_wwEntityModelDiagram_034;
fetch next from dropCursor_wwEntityModelDiagram_034 into @command_wwEntityModelDiagram_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwEntityModelDiagram_034;
  print  @command_wwEntityModelDiagram_034;
  fetch next from dropCursor_wwEntityModelDiagram_034 into @command_wwEntityModelDiagram_034;
end
close dropCursor_wwEntityModelDiagram_034;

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

alter table wwEntityModelDiagram add constraint wwEntityModelDiagram_1_ref foreign key(dataSourceId) references wwDataSources(id);

insert into wwEntityModelDiagram(
  dataSourceId, name, layoutData
  ) select
  dataSourceId, rtrim(cast(name as nvarchar(1024))), layoutData
 from wwEntityModelDiagram_034;


PRINT 'verifying the copy of wwEntityModelDiagram'
declare @test_wwEntityModelDiagram numeric(10)
declare @test_wwEntityModelDiagram_034 numeric(10)
select @test_wwEntityModelDiagram = (Select count(*) from wwEntityModelDiagram)
select @test_wwEntityModelDiagram_034 = (Select count(*) from wwEntityModelDiagram_034)
IF @test_wwEntityModelDiagram = @test_wwEntityModelDiagram_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwEntityModelDiagram_034'', ''xwwEntityModelDiagram_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwEntityModelDiagram_034'


/* wwWSUsage*/
if exists (select * from dbo.sysobjects where id = object_id('wwWSUsage'))
EXEC sp_executesql N'sp_rename ''wwWSUsage'', ''wwWSUsage_034'''
print 'this block drops all indexes and constraints on wwWSUsage_034'
declare @command_wwWSUsage_034 as nvarchar(200);
declare dropCursor_wwWSUsage_034 cursor for select 'drop index wwWSUsage_034.' + name  from dbo.sysindexes where  id = object_id('wwWSUsage_034') union
    select 'alter table wwWSUsage_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwWSUsage_034');
open dropCursor_wwWSUsage_034;
fetch next from dropCursor_wwWSUsage_034 into @command_wwWSUsage_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwWSUsage_034;
  print  @command_wwWSUsage_034;
  fetch next from dropCursor_wwWSUsage_034 into @command_wwWSUsage_034;
end
close dropCursor_wwWSUsage_034;

if not exists (select * from dbo.sysobjects where id = object_id('wwWSUsage'))
create table wwWSUsage(
  UserID         int          not null,
  WSID           int          not null,
  Time           datetime     not null
);


insert into wwWSUsage(
  UserID, WSID, Time
  ) select
  UserID, WSID, Time
 from wwWSUsage_034;


PRINT 'verifying the copy of wwWSUsage'
declare @test_wwWSUsage numeric(10)
declare @test_wwWSUsage_034 numeric(10)
select @test_wwWSUsage = (Select count(*) from wwWSUsage)
select @test_wwWSUsage_034 = (Select count(*) from wwWSUsage_034)
IF @test_wwWSUsage = @test_wwWSUsage_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwWSUsage_034'', ''xwwWSUsage_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwWSUsage_034'


/* wwSQLTests*/
if exists (select * from dbo.sysobjects where id = object_id('wwSQLTests'))
EXEC sp_executesql N'sp_rename ''wwSQLTests'', ''wwSQLTests_034'''
print 'this block drops all indexes and constraints on wwSQLTests_034'
declare @command_wwSQLTests_034 as nvarchar(200);
declare dropCursor_wwSQLTests_034 cursor for select 'drop index wwSQLTests_034.' + name  from dbo.sysindexes where  id = object_id('wwSQLTests_034') union
    select 'alter table wwSQLTests_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwSQLTests_034');
open dropCursor_wwSQLTests_034;
fetch next from dropCursor_wwSQLTests_034 into @command_wwSQLTests_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwSQLTests_034;
  print  @command_wwSQLTests_034;
  fetch next from dropCursor_wwSQLTests_034 into @command_wwSQLTests_034;
end
close dropCursor_wwSQLTests_034;

if not exists (select * from dbo.sysobjects where id = object_id('wwSQLTests'))
create table wwSQLTests(
  Id             int          identity(1,1)  not null,
  dataSourceId   int          not null,
  AQL            nvarchar(max) not null,
  SQL            nvarchar(max) not null,
 constraint pk_wwSQLTests
        primary key (Id)  /* defined as databasekey */ );


insert into wwSQLTests(
  Id, dataSourceId, AQL, SQL
  ) select
  Id, dataSourceId, AQL, SQL
 from wwSQLTests_034;


PRINT 'verifying the copy of wwSQLTests'
declare @test_wwSQLTests numeric(10)
declare @test_wwSQLTests_034 numeric(10)
select @test_wwSQLTests = (Select count(*) from wwSQLTests)
select @test_wwSQLTests_034 = (Select count(*) from wwSQLTests_034)
IF @test_wwSQLTests = @test_wwSQLTests_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwSQLTests_034'', ''xwwSQLTests_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwSQLTests_034'


/* wwSQLTestsParmValues*/
if exists (select * from dbo.sysobjects where id = object_id('wwSQLTestsParmValues'))
EXEC sp_executesql N'sp_rename ''wwSQLTestsParmValues'', ''wwSQLTestsParmValues_034'''
print 'this block drops all indexes and constraints on wwSQLTestsParmValues_034'
declare @command_wwSQLTestsParmValues_034 as nvarchar(200);
declare dropCursor_wwSQLTestsParmValues_034 cursor for select 'drop index wwSQLTestsParmValues_034.' + name  from dbo.sysindexes where  id = object_id('wwSQLTestsParmValues_034') union
    select 'alter table wwSQLTestsParmValues_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwSQLTestsParmValues_034');
open dropCursor_wwSQLTestsParmValues_034;
fetch next from dropCursor_wwSQLTestsParmValues_034 into @command_wwSQLTestsParmValues_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwSQLTestsParmValues_034;
  print  @command_wwSQLTestsParmValues_034;
  fetch next from dropCursor_wwSQLTestsParmValues_034 into @command_wwSQLTestsParmValues_034;
end
close dropCursor_wwSQLTestsParmValues_034;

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

alter table wwSQLTestsParmValues add constraint wwSQLTestsParmValues_1_ref foreign key(QueryID) references wwSQLTests(Id);

insert into wwSQLTestsParmValues(
  Id, QueryID, ParamValueList
  ) select
  Id, QueryID, ParamValueList
 from wwSQLTestsParmValues_034;


PRINT 'verifying the copy of wwSQLTestsParmValues'
declare @test_wwSQLTestsParmValues numeric(10)
declare @test_wwSQLTestsParmValues_034 numeric(10)
select @test_wwSQLTestsParmValues = (Select count(*) from wwSQLTestsParmValues)
select @test_wwSQLTestsParmValues_034 = (Select count(*) from wwSQLTestsParmValues_034)
IF @test_wwSQLTestsParmValues = @test_wwSQLTestsParmValues_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwSQLTestsParmValues_034'', ''xwwSQLTestsParmValues_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwSQLTestsParmValues_034'


/* wwStatAQL*/
if exists (select * from dbo.sysobjects where id = object_id('wwStatAQL'))
EXEC sp_executesql N'sp_rename ''wwStatAQL'', ''wwStatAQL_034'''
print 'this block drops all indexes and constraints on wwStatAQL_034'
declare @command_wwStatAQL_034 as nvarchar(200);
declare dropCursor_wwStatAQL_034 cursor for select 'drop index wwStatAQL_034.' + name  from dbo.sysindexes where  id = object_id('wwStatAQL_034') union
    select 'alter table wwStatAQL_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwStatAQL_034');
open dropCursor_wwStatAQL_034;
fetch next from dropCursor_wwStatAQL_034 into @command_wwStatAQL_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwStatAQL_034;
  print  @command_wwStatAQL_034;
  fetch next from dropCursor_wwStatAQL_034 into @command_wwStatAQL_034;
end
close dropCursor_wwStatAQL_034;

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

insert into wwStatAQL(
  Id, AQL, Hash
  ) select
  Id, AQL, rtrim(cast(Hash as nvarchar(30)))
 from wwStatAQL_034;


PRINT 'verifying the copy of wwStatAQL'
declare @test_wwStatAQL numeric(10)
declare @test_wwStatAQL_034 numeric(10)
select @test_wwStatAQL = (Select count(*) from wwStatAQL)
select @test_wwStatAQL_034 = (Select count(*) from wwStatAQL_034)
IF @test_wwStatAQL = @test_wwStatAQL_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwStatAQL_034'', ''xwwStatAQL_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwStatAQL_034'


/* wwStatSQL*/
if exists (select * from dbo.sysobjects where id = object_id('wwStatSQL'))
EXEC sp_executesql N'sp_rename ''wwStatSQL'', ''wwStatSQL_034'''
print 'this block drops all indexes and constraints on wwStatSQL_034'
declare @command_wwStatSQL_034 as nvarchar(200);
declare dropCursor_wwStatSQL_034 cursor for select 'drop index wwStatSQL_034.' + name  from dbo.sysindexes where  id = object_id('wwStatSQL_034') union
    select 'alter table wwStatSQL_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwStatSQL_034');
open dropCursor_wwStatSQL_034;
fetch next from dropCursor_wwStatSQL_034 into @command_wwStatSQL_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwStatSQL_034;
  print  @command_wwStatSQL_034;
  fetch next from dropCursor_wwStatSQL_034 into @command_wwStatSQL_034;
end
close dropCursor_wwStatSQL_034;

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

insert into wwStatSQL(
  Id, SQL, Hash
  ) select
  Id, SQL, rtrim(cast(Hash as nvarchar(30)))
 from wwStatSQL_034;


PRINT 'verifying the copy of wwStatSQL'
declare @test_wwStatSQL numeric(10)
declare @test_wwStatSQL_034 numeric(10)
select @test_wwStatSQL = (Select count(*) from wwStatSQL)
select @test_wwStatSQL_034 = (Select count(*) from wwStatSQL_034)
IF @test_wwStatSQL = @test_wwStatSQL_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwStatSQL_034'', ''xwwStatSQL_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwStatSQL_034'


/* wwStatParams*/
if exists (select * from dbo.sysobjects where id = object_id('wwStatParams'))
EXEC sp_executesql N'sp_rename ''wwStatParams'', ''wwStatParams_034'''
print 'this block drops all indexes and constraints on wwStatParams_034'
declare @command_wwStatParams_034 as nvarchar(200);
declare dropCursor_wwStatParams_034 cursor for select 'drop index wwStatParams_034.' + name  from dbo.sysindexes where  id = object_id('wwStatParams_034') union
    select 'alter table wwStatParams_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwStatParams_034');
open dropCursor_wwStatParams_034;
fetch next from dropCursor_wwStatParams_034 into @command_wwStatParams_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwStatParams_034;
  print  @command_wwStatParams_034;
  fetch next from dropCursor_wwStatParams_034 into @command_wwStatParams_034;
end
close dropCursor_wwStatParams_034;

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

insert into wwStatParams(
  Id, Params, Hash
  ) select
  Id, Params, rtrim(cast(Hash as nvarchar(30)))
 from wwStatParams_034;


PRINT 'verifying the copy of wwStatParams'
declare @test_wwStatParams numeric(10)
declare @test_wwStatParams_034 numeric(10)
select @test_wwStatParams = (Select count(*) from wwStatParams)
select @test_wwStatParams_034 = (Select count(*) from wwStatParams_034)
IF @test_wwStatParams = @test_wwStatParams_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwStatParams_034'', ''xwwStatParams_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwStatParams_034'


/* wwStatistics*/
if exists (select * from dbo.sysobjects where id = object_id('wwStatistics'))
EXEC sp_executesql N'sp_rename ''wwStatistics'', ''wwStatistics_034'''
print 'this block drops all indexes and constraints on wwStatistics_034'
declare @command_wwStatistics_034 as nvarchar(200);
declare dropCursor_wwStatistics_034 cursor for select 'drop index wwStatistics_034.' + name  from dbo.sysindexes where  id = object_id('wwStatistics_034') union
    select 'alter table wwStatistics_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwStatistics_034');
open dropCursor_wwStatistics_034;
fetch next from dropCursor_wwStatistics_034 into @command_wwStatistics_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwStatistics_034;
  print  @command_wwStatistics_034;
  fetch next from dropCursor_wwStatistics_034 into @command_wwStatistics_034;
end
close dropCursor_wwStatistics_034;

if not exists (select * from dbo.sysobjects where id = object_id('wwStatistics'))
create table wwStatistics(
  ID             int          identity(1,1)  not null,
  AQLID          int          not null, /* foreign key to wwStatAQL.Id */
  SQLID          int          not null, /* foreign key to wwStatSQL.Id */
  ParamID        int          not null, /* foreign key to wwStatParams.Id */
  DataSourceID   int          not null,
  UserID         int          not null, /* foreign key to wwUsers.userId */
  WSID           int          not null,
  WidgetID       int          not null,
  startCall      datetime     not null,
  queryTime      int          not null,
  succeeded      numeric(5,0) not null,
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


PRINT 'verifying the copy of wwStatistics'
declare @test_wwStatistics numeric(10)
declare @test_wwStatistics_034 numeric(10)
select @test_wwStatistics = (Select count(*) from wwStatistics)
select @test_wwStatistics_034 = (Select count(*) from wwStatistics_034)
IF @test_wwStatistics = @test_wwStatistics_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwStatistics_034'', ''xwwStatistics_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwStatistics_034'


/* wwStatErrors*/
if exists (select * from dbo.sysobjects where id = object_id('wwStatErrors'))
EXEC sp_executesql N'sp_rename ''wwStatErrors'', ''wwStatErrors_034'''
print 'this block drops all indexes and constraints on wwStatErrors_034'
declare @command_wwStatErrors_034 as nvarchar(200);
declare dropCursor_wwStatErrors_034 cursor for select 'drop index wwStatErrors_034.' + name  from dbo.sysindexes where  id = object_id('wwStatErrors_034') union
    select 'alter table wwStatErrors_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwStatErrors_034');
open dropCursor_wwStatErrors_034;
fetch next from dropCursor_wwStatErrors_034 into @command_wwStatErrors_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwStatErrors_034;
  print  @command_wwStatErrors_034;
  fetch next from dropCursor_wwStatErrors_034 into @command_wwStatErrors_034;
end
close dropCursor_wwStatErrors_034;

if not exists (select * from dbo.sysobjects where id = object_id('wwStatErrors'))
create table wwStatErrors(
  Id             int          identity(1,1)  not null,
  QueryID        int          not null,
  Error          nvarchar(1024) not null,
 constraint pk_wwStatErrors
        primary key (Id)  /* defined as databasekey */ );


insert into wwStatErrors(
  Id, QueryID, Error
  ) select
  Id, QueryID, rtrim(cast(Error as nvarchar(1024)))
 from wwStatErrors_034;


PRINT 'verifying the copy of wwStatErrors'
declare @test_wwStatErrors numeric(10)
declare @test_wwStatErrors_034 numeric(10)
select @test_wwStatErrors = (Select count(*) from wwStatErrors)
select @test_wwStatErrors_034 = (Select count(*) from wwStatErrors_034)
IF @test_wwStatErrors = @test_wwStatErrors_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwStatErrors_034'', ''xwwStatErrors_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwStatErrors_034'


/* wwExport*/
if exists (select * from dbo.sysobjects where id = object_id('wwExport'))
EXEC sp_executesql N'sp_rename ''wwExport'', ''wwExport_034'''
print 'this block drops all indexes and constraints on wwExport_034'
declare @command_wwExport_034 as nvarchar(200);
declare dropCursor_wwExport_034 cursor for select 'drop index wwExport_034.' + name  from dbo.sysindexes where  id = object_id('wwExport_034') union
    select 'alter table wwExport_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwExport_034');
open dropCursor_wwExport_034;
fetch next from dropCursor_wwExport_034 into @command_wwExport_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwExport_034;
  print  @command_wwExport_034;
  fetch next from dropCursor_wwExport_034 into @command_wwExport_034;
end
close dropCursor_wwExport_034;

if not exists (select * from dbo.sysobjects where id = object_id('wwExport'))
create table wwExport(
  Id             int          identity(1,1)  not null,
  Name           nvarchar(1024) not null,
  ExportContent  nvarchar(max) not null,
  whenUpdated    datetime     not null,
 constraint pk_wwExport
        primary key (Id)  /* defined as databasekey */ );


insert into wwExport(
  Id, Name, ExportContent, whenUpdated
  ) select
  Id, rtrim(cast(Name as nvarchar(1024))), ExportContent, whenUpdated
 from wwExport_034;


PRINT 'verifying the copy of wwExport'
declare @test_wwExport numeric(10)
declare @test_wwExport_034 numeric(10)
select @test_wwExport = (Select count(*) from wwExport)
select @test_wwExport_034 = (Select count(*) from wwExport_034)
IF @test_wwExport = @test_wwExport_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwExport_034'', ''xwwExport_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwExport_034'


/* wwSessionStore*/
if exists (select * from dbo.sysobjects where id = object_id('wwSessionStore'))
EXEC sp_executesql N'sp_rename ''wwSessionStore'', ''wwSessionStore_034'''
print 'this block drops all indexes and constraints on wwSessionStore_034'
declare @command_wwSessionStore_034 as nvarchar(200);
declare dropCursor_wwSessionStore_034 cursor for select 'drop index wwSessionStore_034.' + name  from dbo.sysindexes where  id = object_id('wwSessionStore_034') union
    select 'alter table wwSessionStore_034 drop constraint ' + name  from dbo.sysobjects where  parent_obj = object_id('wwSessionStore_034');
open dropCursor_wwSessionStore_034;
fetch next from dropCursor_wwSessionStore_034 into @command_wwSessionStore_034;
while @@fetch_status = 0
begin
  EXEC sp_executesql @command_wwSessionStore_034;
  print  @command_wwSessionStore_034;
  fetch next from dropCursor_wwSessionStore_034 into @command_wwSessionStore_034;
end
close dropCursor_wwSessionStore_034;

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
  prevExpiresAt  datetime     not null,
 constraint pk_wwSessionStore
        primary key (SessionId)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwSessionStore') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwSessionStore') and name ='userId'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwSessionStore','column','userId'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwSessionStore','column','userId'

alter table wwSessionStore add constraint wwSessionStore_1_ref foreign key(userId) references wwUsers(userId);

insert into wwSessionStore(
  SessionId, userId, authSourceType, authSourceId, samlSessionIndex, samlSubject, 
  oidTokens, refreshToken, prevRefreshToken, issuedAt, lastUsedAt, expiresAt, 
  idleExpiresAt, prevExpiresAt
  ) select
  SessionId, userId, authSourceType, rtrim(cast(authSourceId as nvarchar(255))), rtrim(cast(samlSessionIndex as nvarchar(50))), rtrim(cast(samlSubject as nvarchar(255))), 
  rtrim(cast(oidTokens as nvarchar(4000))), rtrim(cast(refreshToken as nvarchar(64))), rtrim(cast(prevRefreshToken as nvarchar(64))), issuedAt, lastUsedAt, expiresAt, 
  idleExpiresAt, prevExpiresAt
 from wwSessionStore_034;


PRINT 'verifying the copy of wwSessionStore'
declare @test_wwSessionStore numeric(10)
declare @test_wwSessionStore_034 numeric(10)
select @test_wwSessionStore = (Select count(*) from wwSessionStore)
select @test_wwSessionStore_034 = (Select count(*) from wwSessionStore_034)
IF @test_wwSessionStore = @test_wwSessionStore_034
BEGIN
  EXEC sp_executesql N'sp_rename ''wwSessionStore_034'', ''xwwSessionStore_034'''
  PRINT 'copying ended ok'
END

if exists (select * from dbo.sysobjects where id = object_id(N'[istestdatabase]'))
EXEC sp_executesql N'drop table xwwSessionStore_034'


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
if exists (select * from dbo.sysobjects where id = object_id('wwVersion_dataVersion_default'))
alter table wwVersion  drop constraint wwVersion_dataVersion_default
alter table wwVersion  add constraint wwVersion_dataVersion_default default 0 for dataVersion



-- wwEntityModel
if exists (select * from dbo.sysobjects where id = object_id('wwEntityModel_updatedBy_default'))
alter table wwEntityModel  drop constraint wwEntityModel_updatedBy_default
    -- alter table wwEntityModel  add constraint wwEntityModel_updatedBy_default default NULL for updatedBy



-- wwUsers
if exists (select * from dbo.sysobjects where id = object_id('wwUsers_isActive_default'))
alter table wwUsers  drop constraint wwUsers_isActive_default
alter table wwUsers  add constraint wwUsers_isActive_default default 1 for isActive

if exists (select * from dbo.sysobjects where id = object_id('wwUsers_isLockedOut_default'))
alter table wwUsers  drop constraint wwUsers_isLockedOut_default
alter table wwUsers  add constraint wwUsers_isLockedOut_default default 0 for isLockedOut

if exists (select * from dbo.sysobjects where id = object_id('wwUsers_failedPasswordAttemptCount_default'))
alter table wwUsers  drop constraint wwUsers_failedPasswordAttemptCount_default
alter table wwUsers  add constraint wwUsers_failedPasswordAttemptCount_default default 0 for failedPasswordAttemptCount

if exists (select * from dbo.sysobjects where id = object_id('wwUsers_algorithm_default'))
alter table wwUsers  drop constraint wwUsers_algorithm_default
alter table wwUsers  add constraint wwUsers_algorithm_default default 0 for algorithm



-- wwTheme
if exists (select * from dbo.sysobjects where id = object_id('wwTheme_updatedBy_default'))
alter table wwTheme  drop constraint wwTheme_updatedBy_default
    -- alter table wwTheme  add constraint wwTheme_updatedBy_default default NULL for updatedBy



-- wwUserGroups
if exists (select * from dbo.sysobjects where id = object_id('wwUserGroups_owner_default'))
alter table wwUserGroups  drop constraint wwUserGroups_owner_default
    -- alter table wwUserGroups  add constraint wwUserGroups_owner_default default NULL for owner



-- wwUserGroupMembers
if exists (select * from dbo.sysobjects where id = object_id('wwUserGroupMembers_groupId_default'))
alter table wwUserGroupMembers  drop constraint wwUserGroupMembers_groupId_default
    -- alter table wwUserGroupMembers  add constraint wwUserGroupMembers_groupId_default default NULL for groupId



-- wwDirPermissionsDef


-- wwDBTableCounters


-- wwRoles


-- wwDirPermissions


-- wwUserTokenStore
if exists (select * from dbo.sysobjects where id = object_id('wwUserTokenStore_userID_default'))
alter table wwUserTokenStore  drop constraint wwUserTokenStore_userID_default
    -- alter table wwUserTokenStore  add constraint wwUserTokenStore_userID_default default NULL for userID



-- wwStateStorage


-- wwDirTree
if exists (select * from dbo.sysobjects where id = object_id('wwDirTree_owner_default'))
alter table wwDirTree  drop constraint wwDirTree_owner_default
    -- alter table wwDirTree  add constraint wwDirTree_owner_default default NULL for owner



-- wwWorkspaces
if exists (select * from dbo.sysobjects where id = object_id('wwWorkspaces_dirID_default'))
alter table wwWorkspaces  drop constraint wwWorkspaces_dirID_default
    -- alter table wwWorkspaces  add constraint wwWorkspaces_dirID_default default NULL for dirID

if exists (select * from dbo.sysobjects where id = object_id('wwWorkspaces_owner_default'))
alter table wwWorkspaces  drop constraint wwWorkspaces_owner_default
    -- alter table wwWorkspaces  add constraint wwWorkspaces_owner_default default NULL for owner

if exists (select * from dbo.sysobjects where id = object_id('wwWorkspaces_updatedBy_default'))
alter table wwWorkspaces  drop constraint wwWorkspaces_updatedBy_default
    -- alter table wwWorkspaces  add constraint wwWorkspaces_updatedBy_default default NULL for updatedBy



-- wwWorkSpaceFavorites
if exists (select * from dbo.sysobjects where id = object_id('wwWorkSpaceFavorites_userID_default'))
alter table wwWorkSpaceFavorites  drop constraint wwWorkSpaceFavorites_userID_default
    -- alter table wwWorkSpaceFavorites  add constraint wwWorkSpaceFavorites_userID_default default NULL for userID

if exists (select * from dbo.sysobjects where id = object_id('wwWorkSpaceFavorites_wSID_default'))
alter table wwWorkSpaceFavorites  drop constraint wwWorkSpaceFavorites_wSID_default
    -- alter table wwWorkSpaceFavorites  add constraint wwWorkSpaceFavorites_wSID_default default NULL for wSID



-- wwWorkSpaceHomeDir
if exists (select * from dbo.sysobjects where id = object_id('wwWorkSpaceHomeDir_userID_default'))
alter table wwWorkSpaceHomeDir  drop constraint wwWorkSpaceHomeDir_userID_default
    -- alter table wwWorkSpaceHomeDir  add constraint wwWorkSpaceHomeDir_userID_default default NULL for userID

if exists (select * from dbo.sysobjects where id = object_id('wwWorkSpaceHomeDir_dirID_default'))
alter table wwWorkSpaceHomeDir  drop constraint wwWorkSpaceHomeDir_dirID_default
    -- alter table wwWorkSpaceHomeDir  add constraint wwWorkSpaceHomeDir_dirID_default default NULL for dirID



-- wwWorkSpaceRecent
if exists (select * from dbo.sysobjects where id = object_id('wwWorkSpaceRecent_userID_default'))
alter table wwWorkSpaceRecent  drop constraint wwWorkSpaceRecent_userID_default
    -- alter table wwWorkSpaceRecent  add constraint wwWorkSpaceRecent_userID_default default NULL for userID

if exists (select * from dbo.sysobjects where id = object_id('wwWorkSpaceRecent_wSID_default'))
alter table wwWorkSpaceRecent  drop constraint wwWorkSpaceRecent_wSID_default
    -- alter table wwWorkSpaceRecent  add constraint wwWorkSpaceRecent_wSID_default default NULL for wSID



-- wwWidgetTemplates
if exists (select * from dbo.sysobjects where id = object_id('wwWidgetTemplates_dirID_default'))
alter table wwWidgetTemplates  drop constraint wwWidgetTemplates_dirID_default
    -- alter table wwWidgetTemplates  add constraint wwWidgetTemplates_dirID_default default NULL for dirID

if exists (select * from dbo.sysobjects where id = object_id('wwWidgetTemplates_owner_default'))
alter table wwWidgetTemplates  drop constraint wwWidgetTemplates_owner_default
    -- alter table wwWidgetTemplates  add constraint wwWidgetTemplates_owner_default default NULL for owner



-- wwImages


-- wwAppSettings


-- wwAppPermissions


-- wwDataPermissions
if exists (select * from dbo.sysobjects where id = object_id('wwDataPermissions_dataPermissionID_default'))
alter table wwDataPermissions  drop constraint wwDataPermissions_dataPermissionID_default
    -- alter table wwDataPermissions  add constraint wwDataPermissions_dataPermissionID_default default NULL for dataPermissionID



-- wwDataPermissionsDef


-- wwNewDevices


-- wwDataSources


-- wwResource
if exists (select * from dbo.sysobjects where id = object_id('wwResource_dirId_default'))
alter table wwResource  drop constraint wwResource_dirId_default
    -- alter table wwResource  add constraint wwResource_dirId_default default NULL for dirId



-- wwEntityModelDiagram
if exists (select * from dbo.sysobjects where id = object_id('wwEntityModelDiagram_dataSourceId_default'))
alter table wwEntityModelDiagram  drop constraint wwEntityModelDiagram_dataSourceId_default
    -- alter table wwEntityModelDiagram  add constraint wwEntityModelDiagram_dataSourceId_default default NULL for dataSourceId



-- wwWSUsage


-- wwSQLTests


-- wwSQLTestsParmValues
if exists (select * from dbo.sysobjects where id = object_id('wwSQLTestsParmValues_QueryID_default'))
alter table wwSQLTestsParmValues  drop constraint wwSQLTestsParmValues_QueryID_default
    -- alter table wwSQLTestsParmValues  add constraint wwSQLTestsParmValues_QueryID_default default NULL for QueryID



-- wwStatAQL


-- wwStatSQL


-- wwStatParams


-- wwStatistics
if exists (select * from dbo.sysobjects where id = object_id('wwStatistics_AQLID_default'))
alter table wwStatistics  drop constraint wwStatistics_AQLID_default
    -- alter table wwStatistics  add constraint wwStatistics_AQLID_default default NULL for AQLID

if exists (select * from dbo.sysobjects where id = object_id('wwStatistics_SQLID_default'))
alter table wwStatistics  drop constraint wwStatistics_SQLID_default
    -- alter table wwStatistics  add constraint wwStatistics_SQLID_default default NULL for SQLID

if exists (select * from dbo.sysobjects where id = object_id('wwStatistics_ParamID_default'))
alter table wwStatistics  drop constraint wwStatistics_ParamID_default
    -- alter table wwStatistics  add constraint wwStatistics_ParamID_default default NULL for ParamID

if exists (select * from dbo.sysobjects where id = object_id('wwStatistics_UserID_default'))
alter table wwStatistics  drop constraint wwStatistics_UserID_default
    -- alter table wwStatistics  add constraint wwStatistics_UserID_default default NULL for UserID



-- wwStatErrors


-- wwExport


-- wwSessionStore
if exists (select * from dbo.sysobjects where id = object_id('wwSessionStore_userId_default'))
alter table wwSessionStore  drop constraint wwSessionStore_userId_default
    -- alter table wwSessionStore  add constraint wwSessionStore_userId_default default NULL for userId


