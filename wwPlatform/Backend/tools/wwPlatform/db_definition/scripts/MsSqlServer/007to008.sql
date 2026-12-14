if not exists (select 1 from sys.objects where object_id = object_id('wwDataSources') and schema_id = schema_id(N'dbo'))
create table wwDataSources(
  Id             int          identity(1,1)  not null,
  Name           nvarchar(100) not null,
  ConnectionString nvarchar(1024) not null,
  TimeZone       nvarchar(1024) not null,
 constraint pk_wwDataSources
        primary key (Id)  /* defined as databasekey */ );


UPDATE [dbo].[wwVersion] SET VersionStr='0.08'
