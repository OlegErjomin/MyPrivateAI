if exists (select 1 from sys.objects where object_id = object_id('wwEntityModelDiagram') and schema_id = schema_id(N'dbo'))
DROP TABLE wwEntityModelDiagram;

create table wwEntityModelDiagram(
  dataSourceId   int          not null, /* foreign key to wwDataSources.id */
  name           nvarchar(1024) not null,
  layoutData     nvarchar(max) not null,
 constraint pk_wwEntityModelDiagram
        primary key (dataSourceId, name)  /* defined as databasekey */ );

if exists(SELECT 1 FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwEntityModelDiagram') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwEntityModelDiagram') and name ='dataSourceId'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwEntityModelDiagram','column','dataSourceId'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDataSources.id', 'user', dbo, 'table', 'wwEntityModelDiagram','column','dataSourceId'

UPDATE [dbo].[wwVersion] SET VersionStr='0.29'
