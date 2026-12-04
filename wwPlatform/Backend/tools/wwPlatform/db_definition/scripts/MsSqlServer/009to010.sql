

DROP TABLE wwDataSources;


create table wwDataSources(
  Id             int          identity(1,1)  not null,
  Name           nvarchar(100) not null,
  ConnectionString nvarchar(max) not null,
  TimeZone       nvarchar(max) not null,
 constraint pk_wwDataSources
        primary key (Id)  /* defined as databasekey */ );

SET IDENTITY_INSERT wwDataSources ON;
INSERT INTO wwDataSources (Id,Name,ConnectionString,TimeZone) VALUES (1,'Default','','');
SET IDENTITY_INSERT wwDataSources OFF;


EXEC sp_rename 'wwEntityModel', 'wwEntityModelOld';

EXEC sp_rename 'pk_wwEntityModel', 'pk_wwEntityModelOld';

if not exists (select * from dbo.sysobjects where id = object_id('wwEntityModel'))
create table wwEntityModel(
  dataSourceId   int          not null,
  data           nvarchar(max) not null,
  dateSaved      datetime     not null,
  updatedBy      int          null,
 constraint pk_wwEntityModel
        primary key (dataSourceId)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwEntityModel') and minor_id=0)
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwEntityModel'

execute sp_addextendedproperty 'MS_Description', 'Leo:', 'user', dbo, 'table', 'wwEntityModel'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwEntityModel') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwEntityModel') and name ='updatedBy'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwEntityModel','column','updatedBy'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId[nullable]', 'user', dbo, 'table', 'wwEntityModel','column','updatedBy'

-- [nullable]  / properties 
alter table wwEntityModel with nocheck add constraint wwEntityModel_1_ref foreign key(updatedBy) references wwUsers(userId);


INSERT INTO wwEntityModel (DataSourceId,data,datesaved)
VALUES (1,(select data from wwEntityModelOld where id=(select max(id) from wwEntityModelOld)),(select dateSaved from wwEntityModelOld where id=(select max(id) from wwEntityModelOld)))


DROP TABLE wwEntityModelOld;


ALTER TABLE wwDataPermissionsDef ADD dataSourceId [int] DEFAULT 1 NOT NULL;  

UPDATE [dbo].[wwVersion] SET VersionStr='0.10';

