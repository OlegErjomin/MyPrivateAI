DELETE FROM wwStatistics;
DELETE FROM wwStatAQL;
DELETE FROM wwStatSQL;
DELETE FROM wwStatErrors;

if not exists (select * from dbo.sysobjects where id = object_id('wwStatParams'))
create table wwStatParams(
  Id             int          identity(1,1)  not null,
  Params         nvarchar(max) not null,
  Hash           nvarchar(30) not null,
 constraint pk_wwStatParams
        primary key (Id)  /* defined as databasekey */ );

/*  candidate key  */
if not exists (select * from dbo.sysindexes where name = 'wwStatParams_Hash'  and id = object_id('wwStatParams'))
if exists (select * from dbo.sysobjects where id =  object_id('wwStatParams')) -- test that table exists
create unique index wwStatParams_Hash on wwStatParams(Hash);

if not exists (select * from dbo.sysindexes where name = 'IX_wwStatistics')
CREATE NONCLUSTERED INDEX [IX_wwStatistics] ON [dbo].[wwStatistics]([startCall] ASC) INCLUDE([succeeded],[DataSourceID],[UserID],[SQLID]);

if exists (select * from dbo.sysobjects where id =  object_id('wwStatistics')) -- test that table exists
ALTER TABLE wwStatistics DROP COLUMN Parameters;
ALTER TABLE wwStatistics DROP COLUMN endCall;
ALTER TABLE wwStatistics ADD ParamID int NOT NULL;

UPDATE [dbo].[wwVersion] SET VersionStr='0.32'
