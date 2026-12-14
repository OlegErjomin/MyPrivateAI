if not exists (select 1 from sys.objects where object_id = object_id('wwNewDevices') and schema_id = schema_id(N'dbo'))
create table wwNewDevices(
  Id             int          identity(1,1)  not null,
  UserID         int          not null,
  Fingerprint    nvarchar(max) not null,
  Time           datetime     not null,
  Token          nvarchar(max) null,
  DeviceName     nvarchar(max) not null,
  Approved       bit not null
);

UPDATE [dbo].[wwVersion] SET VersionStr='0.28'
