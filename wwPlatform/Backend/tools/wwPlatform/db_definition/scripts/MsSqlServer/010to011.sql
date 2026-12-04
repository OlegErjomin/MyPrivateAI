if not exists (select * from dbo.sysobjects where id = object_id('wwResource'))
create table wwResource(
  id             int          identity(1,1)  not null,
  dirId          int          not null, /* foreign key to wwDirTree.dirid */
  Name           nvarchar(255) null,
  Guid           nvarchar(100) not null,
  MimeType       nvarchar(100) null,
  Data           image        null,
 constraint pk_wwResource
        primary key (id)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwResource') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwResource') and name ='dirId'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwResource','column','dirId'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDirTree.dirid', 'user', dbo, 'table', 'wwResource','column','dirId'



if not exists (select * from dbo.sysobjects where id = object_id('wwResourceURL'))
create table wwResourceURL(
  dirId          int          not null, /* foreign key to wwDirTree.dirid */
  URL            nvarchar(2048) not null
);

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwResourceURL') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwResourceURL') and name ='dirId'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwResourceURL','column','dirId'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDirTree.dirid', 'user', dbo, 'table', 'wwResourceURL','column','dirId'

alter table wwResource with nocheck add constraint wwResource_1_ref foreign key(dirId) references wwDirTree(dirid);

alter table wwResourceURL with nocheck add constraint wwResourceURL_1_ref foreign key(dirId) references wwDirTree(dirid);

UPDATE [dbo].[wwVersion] SET VersionStr='0.11';
