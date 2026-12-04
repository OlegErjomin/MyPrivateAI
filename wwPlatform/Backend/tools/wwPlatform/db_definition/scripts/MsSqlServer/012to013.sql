if not exists (select 1 from sys.indexes where name = 'wwDataSources_Name'  and object_id = object_id('wwDataSources'))
if exists (select 1 from sys.objects where object_id =  object_id('wwDataSources') and schema_id = schema_id(N'dbo')) -- test that table exists
create unique index wwDataSources_Name on wwDataSources(Name);

ALTER TABLE wwResource ADD DateUpdated datetime NOT NULL default(getdate()), Thumbnail image NULL;

UPDATE [dbo].[wwVersion] SET VersionStr='0.13';
