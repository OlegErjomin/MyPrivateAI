if not exists (select 1 from sys.objects where object_id = object_id('wwEntityModelDiagram') and schema_id = schema_id(N'dbo'))
create table wwEntityModelDiagram(
  dataSourceId   int          not null, /* foreign key to wwDataSources.id */
  userId         int          not null, /* foreign key to wwUsers.userId */
  layoutData     nvarchar(max) not null,
 constraint pk_wwEntityModelDiagram
        primary key (dataSourceId, userId)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwEntityModelDiagram') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwEntityModelDiagram') and name ='dataSourceId'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwEntityModelDiagram','column','dataSourceId'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDataSources.id', 'user', dbo, 'table', 'wwEntityModelDiagram','column','dataSourceId'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwEntityModelDiagram') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwEntityModelDiagram') and name ='userId'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwEntityModelDiagram','column','userId'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwEntityModelDiagram','column','userId'

alter table wwEntityModelDiagram with nocheck add constraint wwEntityModelDiagram_1_ref foreign key(dataSourceId) references wwDataSources(id);
alter table wwEntityModelDiagram with nocheck add constraint wwEntityModelDiagram_2_ref foreign key(userId) references wwUsers(userId);
    
UPDATE [dbo].[wwVersion] SET VersionStr='0.18';







