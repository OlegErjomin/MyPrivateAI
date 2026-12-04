drop table wwResource
create table wwResource(
  id             number(10)   not null,
  dirId          number(10)   not null, /* foreign key to wwDirTree.dirid */
  Name           varchar2(255 char) null,
  MimeType       varchar2(100 char) null,
  Data           blob         null,
 constraint pk_wwResource
        primary key (id)  /* defined as databasekey */ )
/


comment on column wwResource.dirId IS 'foreign key to wwDirTree.dirid'
/


create sequence seq_wwResource Start With 3601
/


create or replace trigger trg_id_wwResource
  before insert on wwResource
  for each row
  begin
    select seq_wwResource.nextval into :new.id from dual;
  end;
/

/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwResource  allocate extent
/

drop table wwResourceURL

alter table wwResource add constraint wwResource_1_ref foreign key(dirId) references wwDirTree(dirid)
/

alter table wwDirTree drop constraint wwDirTree_1_ref;
/

alter table wwDirTree drop constraint wwDirTree_2_ref;
/

declare
  l_exst number;
  last_dirId number;
begin
   select count(*) 
     into l_exst
     from wwDirTree
    where name='Resources'

  if l_exst = 0
  then
    insert into wwDirTree(Name, Parent, Owner) values('Resources',0,1)
    
    select seq_wwDirTree.nextval into last_dirId from dual;
    INSERT INTO wwDirPermissions (UserID, DirID, PermissionsAdded, PermissionsDenied ) VALUES ( -1, last_dirId, 1, 0);
    INSERT INTO wwDirPermissions (UserID, DirID, PermissionsAdded, PermissionsDenied ) VALUES ( -2, last_dirId, 15, 0);

  end if;
end;
/

alter table wwDirTree with nocheck add constraint wwDirTree_1_ref foreign key(owner) references wwUsers(userId);
/

alter table wwDirTree with nocheck add constraint wwDirTree_2_ref foreign key(parent) references wwDirTree(dirId);
/

alter table wwWorkSpaceFavorites add constraint wwWorkSpaceFavorites_1_ref foreign key(userID) references wwUsers(userId)
/

alter table wwWorkSpaceFavorites add constraint wwWorkSpaceFavorites_2_ref foreign key(wSID) references wwWorkspaces(WSID)
/

alter table wwWorkSpaceRecent add constraint wwWorkSpaceRecent_2_ref foreign key(wSID) references wwWorkspaces(WSID)
/

update wwVersion set versionStr='0.12'
/

