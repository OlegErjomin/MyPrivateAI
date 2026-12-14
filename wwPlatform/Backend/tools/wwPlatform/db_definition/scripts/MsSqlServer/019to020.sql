if not exists (select 1 from sys.objects where object_id = object_id('wwWSUsage') and schema_id = schema_id(N'dbo'))
create table wwWSUsage(
  UserID         int          not null,
  WSID           int          not null,
  Time           datetime     not null
);

UPDATE [dbo].[wwVersion] SET VersionStr='0.20';
