ALTER TABLE [dbo].[wwAppSettings] ADD EnvVarName nvarchar(255) null

UPDATE [dbo].[wwVersion] SET VersionStr='0.34';
