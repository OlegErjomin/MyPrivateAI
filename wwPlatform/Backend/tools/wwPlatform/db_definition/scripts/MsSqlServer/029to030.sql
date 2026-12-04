if not exists (select * from dbo.sysobjects where id = object_id('wwStatAQL'))
create table wwStatAQL(
  Id             int          identity(1,1)  not null,
  AQL            nvarchar(max) not null,
  Hash           nvarchar(30) not null,
 constraint pk_wwStatAQL
        primary key (Id)  /* defined as databasekey */ );


/*  candidate key  */
if not exists (select * from dbo.sysindexes where name = 'wwStatAQL_Hash'  and id = object_id('wwStatAQL'))
if exists (select * from dbo.sysobjects where id =  object_id('wwStatAQL')) -- test that table exists
create unique index wwStatAQL_Hash on wwStatAQL(Hash);



if not exists (select * from dbo.sysobjects where id = object_id('wwStatSQL'))
create table wwStatSQL(
  Id             int          identity(1,1)  not null,
  SQL            nvarchar(max) not null,
  Hash           nvarchar(30) not null,
 constraint pk_wwStatSQL
        primary key (Id)  /* defined as databasekey */ );


/*  candidate key  */
if not exists (select * from dbo.sysindexes where name = 'wwStatSQL_Hash'  and id = object_id('wwStatSQL'))
if exists (select * from dbo.sysobjects where id =  object_id('wwStatSQL')) -- test that table exists
create unique index wwStatSQL_Hash on wwStatSQL(Hash);

if not exists (select * from dbo.sysobjects where id = object_id('wwStatistics'))
create table wwStatistics(
  ID             int          identity(1,1)  not null,
  AQLID          int          not null, /* foreign key to wwStatAQL.Id */
  SQLID          int          not null, /* foreign key to wwStatSQL.Id */
  Parameters     nvarchar(max) not null,
  DataSourceID   int          not null,
  UserID         int          not null, /* foreign key to wwUsers.userId */
  WSID           int          not null,
  WidgetID       bigint          not null,
  startCall      datetime     not null,
  endCall        datetime     not null,
  queryTime      float          not null,
  succeeded      numeric(5,0) not null,
 constraint pk_wwStatistics
        primary key (ID)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwStatistics') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwStatistics') and name ='AQLID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwStatistics','column','AQLID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwStatAQL.Id', 'user', dbo, 'table', 'wwStatistics','column','AQLID'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwStatistics') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwStatistics') and name ='SQLID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwStatistics','column','SQLID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwStatSQL.Id', 'user', dbo, 'table', 'wwStatistics','column','SQLID'

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwStatistics') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwStatistics') and name ='UserID'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwStatistics','column','UserID'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwUsers.userId', 'user', dbo, 'table', 'wwStatistics','column','UserID'

alter table wwStatistics with nocheck add constraint wwStatistics_1_ref foreign key(AQLID) references wwStatAQL(Id);
alter table wwStatistics with nocheck add constraint wwStatistics_2_ref foreign key(SQLID) references wwStatSQL(Id);
alter table wwStatistics with nocheck add constraint wwStatistics_3_ref foreign key(UserID) references wwUsers(userId);

UPDATE [dbo].[wwVersion] SET VersionStr='0.30'