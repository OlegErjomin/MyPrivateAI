
create table wwResource(
  id             number(10)   not null,
  dirId          number(10)   not null, /* foreign key to wwDirTree.dirid */
  Name           varchar2(255 char) null,
  Guid           varchar2(100 char) not null,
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



create table wwResourceURL(
  dirId          number(10)   not null, /* foreign key to wwDirTree.dirid */
  URL            varchar2(2048 char) not null
)
/


comment on column wwResourceURL.dirId IS 'foreign key to wwDirTree.dirid'
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwResourceURL  allocate extent
/

alter table wwResource add constraint wwResource_1_ref foreign key(dirId) references wwDirTree(dirid)
/

alter table wwResourceURL add constraint wwResourceURL_1_ref foreign key(dirId) references wwDirTree(dirid)
/

update wwVersion set versionStr='0.11'
/

