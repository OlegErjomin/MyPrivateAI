SET ANSI_PADDING OFF; /* to prevent MSSQLServer from appending spaces to columns */

if exists (select 1 from sys.objects where object_id = object_id('wwAppPermissions') and schema_id = schema_id(N'dbo')) and exists (select 1 from sys.objects where object_id = object_id('wwGlobalPermissions') and schema_id = schema_id(N'dbo'))
  DROP TABLE wwAppPermissions;

if exists (select 1 from sys.objects where object_id = object_id('wwLogging') and schema_id = schema_id(N'dbo'))
  DROP TABLE wwLogging;

if exists (select 1 from sys.objects where object_id = object_id('wwLog') and schema_id = schema_id(N'dbo'))
  DROP TABLE wwLog; 

if exists (select 1 from sys.objects where object_id = object_id('wwGlobalPermissions') and schema_id = schema_id(N'dbo'))
  exec sp_rename wwGlobalPermissions, wwAppPermissions;

if exists (select 1 from sys.objects where object_id = object_id('wwPermissions') and schema_id = schema_id(N'dbo'))
  exec sp_rename wwPermissions, wwDirPermissionsDef;

if exists (select 1 from sys.objects where object_id = object_id('wwNotification') and schema_id = schema_id(N'dbo'))
  exec sp_rename wwNotification, wwDBTableCounters;

UPDATE [dbo].[wwVersion] SET VersionStr='0.04'
