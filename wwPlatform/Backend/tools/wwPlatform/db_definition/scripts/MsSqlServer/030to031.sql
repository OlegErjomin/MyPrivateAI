if not exists (select * from dbo.sysobjects where id = object_id('wwStatErrors'))
create table wwStatErrors(
  Id             int          identity(1,1)  not null,
  QueryID        int          not null,
  Error          nvarchar(1024) not null,
 constraint pk_wwStatErrors
        primary key (Id)  /* defined as databasekey */ );

UPDATE [dbo].[wwVersion] SET VersionStr='0.31'
