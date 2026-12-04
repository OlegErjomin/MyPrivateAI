if exists (select 1 from sys.objects where object_id = object_id('wwDBTableCounters') and schema_id = schema_id(N'dbo'))
  DROP TABLE wwDBTableCounters; 

if not exists (select 1 from sys.objects where object_id = object_id('wwDBTableCounters') and schema_id = schema_id(N'dbo'))
create table wwDBTableCounters(
  TableName      nvarchar(30) not null,
  counter        int          not null,
 constraint pk_wwDBTableCounters
        primary key (TableName)  /* defined as databasekey */ );

INSERT INTO wwAppPermissions(groupOrUserID,permissionId) VALUES (-2,16);

UPDATE [dbo].[wwVersion] SET VersionStr='0.06'
