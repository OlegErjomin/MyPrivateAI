if exists (select * from dbo.sysobjects where id = object_id('wwResource'))
drop table wwResource

if not exists (select * from dbo.sysobjects where id = object_id('wwResource'))
create table wwResource(
  id             int          identity(1,1)  not null,
  dirId          int          not null, /* foreign key to wwDirTree.dirid */
  Name           nvarchar(255) null,
  MimeType       nvarchar(100) null,
  Data           image        null,
 constraint pk_wwResource
        primary key (id)  /* defined as databasekey */ );

if exists(SELECT * FROM   sys.extended_properties WHERE  name = 'MS_Description' and major_id = OBJECT_ID('wwResource') and minor_id=(select column_id from sys.all_columns where object_id =  OBJECT_ID('wwResource') and name ='dirId'))
execute sp_dropextendedproperty 'MS_Description', 'user', dbo, 'table', 'wwResource','column','dirId'

execute sp_addextendedproperty 'MS_Description', 'foreign key to wwDirTree.dirid', 'user', dbo, 'table', 'wwResource','column','dirId'

if exists (select * from dbo.sysobjects where id = object_id('wwResourceURL'))
drop table wwResourceURL

IF EXISTS (SELECT * FROM sys.objects o WHERE o.object_id = object_id(N'[dbo].[wwDirTree_1_ref]') AND OBJECTPROPERTY(o.object_id, N'IsForeignKey') = 1)
alter table wwDirTree drop constraint wwDirTree_1_ref;

IF EXISTS (SELECT * FROM sys.objects o WHERE o.object_id = object_id(N'[dbo].[wwDirTree_2_ref]') AND OBJECTPROPERTY(o.object_id, N'IsForeignKey') = 1)
alter table wwDirTree drop constraint wwDirTree_2_ref;

if not exists (select * from wwDirTree where name='Resources')
begin
    declare @resTreeId int
    
    insert into wwDirTree(Name, Parent, Owner) values('Resources',0,1)
    select @resTreeId = @@IDENTITY 
    INSERT INTO wwDirPermissions (UserID, DirID, PermissionsAdded, PermissionsDenied ) VALUES ( -1, @resTreeId, 1, 0)
    INSERT INTO wwDirPermissions (UserID, DirID, PermissionsAdded, PermissionsDenied ) VALUES ( -2, @resTreeId, 15, 0)
end

IF NOT EXISTS (SELECT * FROM sys.objects o WHERE o.object_id = object_id(N'[dbo].[wwDirTree_1_ref]') AND OBJECTPROPERTY(o.object_id, N'IsForeignKey') = 1)
alter table wwDirTree with nocheck add constraint wwDirTree_1_ref foreign key(owner) references wwUsers(userId);

IF NOT EXISTS (SELECT * FROM sys.objects o WHERE o.object_id = object_id(N'[dbo].[wwDirTree_2_ref]') AND OBJECTPROPERTY(o.object_id, N'IsForeignKey') = 1)
alter table wwDirTree with nocheck add constraint wwDirTree_2_ref foreign key(parent) references wwDirTree(dirId);

IF NOT EXISTS (SELECT * FROM sys.objects o WHERE o.object_id = object_id(N'[dbo].[wwWorkSpaceFavorites_1_ref]') AND OBJECTPROPERTY(o.object_id, N'IsForeignKey') = 1)
alter table wwWorkSpaceFavorites with nocheck add constraint wwWorkSpaceFavorites_1_ref foreign key(userID) references wwUsers(userId)

IF NOT EXISTS (SELECT * FROM sys.objects o WHERE o.object_id = object_id(N'[dbo].[wwWorkSpaceFavorites_2_ref]') AND OBJECTPROPERTY(o.object_id, N'IsForeignKey') = 1)
alter table wwWorkSpaceFavorites with nocheck add constraint wwWorkSpaceFavorites_2_ref foreign key(wSID) references wwWorkspaces(WSID)

IF NOT EXISTS (SELECT * FROM sys.objects o WHERE o.object_id = object_id(N'[dbo].[wwWorkSpaceRecent_2_ref]') AND OBJECTPROPERTY(o.object_id, N'IsForeignKey') = 1)
alter table wwWorkSpaceRecent with nocheck add constraint wwWorkSpaceRecent_2_ref foreign key(wSID) references wwWorkspaces(WSID)

UPDATE [dbo].[wwVersion] SET VersionStr='0.12';
