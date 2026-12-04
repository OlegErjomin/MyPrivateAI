SET ANSI_PADDING OFF; /* to prevent MSSQLServer from appending spaces to columns */

if not exists (select 1 from sys.objects where object_id = object_id('wwAppPermissions') and schema_id = schema_id(N'dbo'))
create table wwAppPermissions(
  id             int          not null,
  name           nvarchar(64) not null,
  label          nvarchar(255) not null,
 constraint pk_wwAppPermissions
        primary key (id)  /* defined as databasekey */ );

if not exists (select 1 from sys.objects where object_id = object_id('wwGlobalPermissions') and schema_id = schema_id(N'dbo'))
begin
create table wwGlobalPermissions(
  groupOrUserID  int          not null,
  permissionId   int          not null,
 constraint pk_wwGlobalPermissions
        primary key (groupOrUserID, permissionId)  /* defined as databasekey */ )
INSERT INTO [dbo].[wwGlobalPermissions]([groupOrUserID],[permissionId]) VALUES (-2,1)
INSERT INTO [dbo].[wwGlobalPermissions]([groupOrUserID],[permissionId]) VALUES (-2,2)
INSERT INTO [dbo].[wwGlobalPermissions]([groupOrUserID],[permissionId]) VALUES (-2,3)
INSERT INTO [dbo].[wwGlobalPermissions]([groupOrUserID],[permissionId]) VALUES (-2,4)
INSERT INTO [dbo].[wwGlobalPermissions]([groupOrUserID],[permissionId]) VALUES (-2,5)
INSERT INTO [dbo].[wwGlobalPermissions]([groupOrUserID],[permissionId]) VALUES (-2,6)
INSERT INTO [dbo].[wwGlobalPermissions]([groupOrUserID],[permissionId]) VALUES (-2,7)
INSERT INTO [dbo].[wwGlobalPermissions]([groupOrUserID],[permissionId]) VALUES (-2,8)
INSERT INTO [dbo].[wwGlobalPermissions]([groupOrUserID],[permissionId]) VALUES (-2,9)
INSERT INTO [dbo].[wwGlobalPermissions]([groupOrUserID],[permissionId]) VALUES (-2,10)
INSERT INTO [dbo].[wwGlobalPermissions]([groupOrUserID],[permissionId]) VALUES (-2,11)
INSERT INTO [dbo].[wwGlobalPermissions]([groupOrUserID],[permissionId]) VALUES (-2,12)
INSERT INTO [dbo].[wwGlobalPermissions]([groupOrUserID],[permissionId]) VALUES (-2,13)
INSERT INTO [dbo].[wwGlobalPermissions]([groupOrUserID],[permissionId]) VALUES (-2,15)
end;

if not exists (select 1 from sys.objects where object_id = object_id('wwNotification') and schema_id = schema_id(N'dbo'))
create table wwNotification(
  id             int          not null,
  counter        int          not null,
  description    nvarchar(64) not null,
 constraint pk_wwNotification
        primary key (id)  /* defined as databasekey */ );

UPDATE [dbo].[wwVersion] SET VersionStr='0.02'
