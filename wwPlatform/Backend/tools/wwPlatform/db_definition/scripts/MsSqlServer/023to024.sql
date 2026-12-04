if not exists (select 1 from sys.objects where object_id = object_id('wwSQLTestsParmValues') and schema_id = schema_id(N'dbo'))
create table wwSQLTestsParmValues(
  Id             int          identity(1,1)  not null,
  QueryID        int          not null, /* foreign key to wwSQLTests.Id */
  ParamValueList nvarchar(max) not null,
 constraint pk_wwSQLTestsParmValues
        primary key (Id)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwSQLTestsParmValues') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwSQLTestsParmValues') and name ='QueryID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwSQLTestsParmValues','column','QueryID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwSQLTests.Id', 'user', dbo, 'table', 'wwSQLTestsParmValues','column','QueryID'

alter table wwSQLTestsParmValues with nocheck add constraint wwSQLTestsParmValues_1_ref foreign key(QueryID) references wwSQLTests(Id);

UPDATE [dbo].[wwVersion] SET VersionStr='0.24';