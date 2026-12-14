if not exists (select 1 from sys.objects where object_id = object_id('wwDataPermissions') and schema_id = schema_id(N'dbo'))
create table wwDataPermissions(
  dataPermissionID int          constraint wwDataPermissions_dataPermissionID_default default -1 not null,
  aql            nvarchar(max) null,
  userID         int          null
);


if not exists (select 1 from sys.objects where object_id = object_id('wwDataPermissionsDef') and schema_id = schema_id(N'dbo'))
create table wwDataPermissionsDef(
  id             int          identity(1,1)  not null,
  entity         nvarchar(100) not null,
  title          nvarchar(100) null,
  dataPermissions int          not null,
  dataFilter     nvarchar(max) null,
 constraint pk_wwDataPermissionsDef
        primary key (id)  /* defined as databasekey */ );

UPDATE [dbo].[wwVersion] SET VersionStr='0.05'