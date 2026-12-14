ALTER TABLE [dbo].[wwDataSources] ADD serverType numeric(5,0) not null default 2

UPDATE [dbo].[wwVersion] SET VersionStr='0.22';