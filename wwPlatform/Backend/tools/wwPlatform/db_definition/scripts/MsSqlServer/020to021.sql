ALTER TABLE [dbo].[wwDataSources] ADD analyzeOnStartup numeric(5,0) not null default 1

UPDATE [dbo].[wwVersion] SET VersionStr='0.21';