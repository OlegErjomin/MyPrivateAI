if not exists (select 1 from sys.objects where object_id = object_id('wwSQLTests') and schema_id = schema_id(N'dbo'))
create table wwSQLTests(
  Id             int          identity(1,1)  not null,
  dataSourceId   int          not null,
  AQL            nvarchar(max) not null,
  SQL            nvarchar(max) not null,
 constraint pk_wwSQLTests
        primary key (Id)  /* defined as databasekey */ );

UPDATE [dbo].[wwVersion] SET VersionStr='0.23';