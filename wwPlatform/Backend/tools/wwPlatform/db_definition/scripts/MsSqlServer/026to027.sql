alter table wwUsers add algorithm int not null CONSTRAINT wwUsers_algorithm_default DEFAULT 0

UPDATE [dbo].[wwVersion] SET VersionStr='0.27'
