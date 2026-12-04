if not exists (select * from dbo.sysobjects where id = object_id('wwExport'))
create table wwExport(
  Id             int          identity(1,1)  not null,
  Name           nvarchar(1024) not null,
  ExportContent  nvarchar(max) not null,
  whenUpdated    datetime     not null,
 constraint pk_wwExport
        primary key (Id)  /* defined as databasekey */ );

UPDATE [dbo].[wwVersion] SET VersionStr='0.33'
