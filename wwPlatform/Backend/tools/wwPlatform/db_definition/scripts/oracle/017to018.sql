
create table wwEntityModelDiagram(
  dataSourceId   number(10)   not null, /* foreign key to wwDataSources.id */
  userId         number(10)   not null, /* foreign key to wwUsers.userId */
  layoutData     clob         not null,
 constraint pk_wwEntityModelDiagram
        primary key (dataSourceId, userId)  /* defined as databasekey */ )
/


comment on column wwEntityModelDiagram.dataSourceId IS 'foreign key to wwDataSources.id'
/


comment on column wwEntityModelDiagram.userId IS 'foreign key to wwUsers.userId'
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwEntityModelDiagram  allocate extent
/

alter table wwEntityModelDiagram add constraint wwEntityModelDiagram_1_ref foreign key(dataSourceId) references wwDataSources(id);
alter table wwEntityModelDiagram add constraint wwEntityModelDiagram_2_ref foreign key(userId) references wwUsers(userId);

update wwVersion set versionStr='0.18'
/
