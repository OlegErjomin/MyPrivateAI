DROP TABLE wwEntityModelDiagram;

create table wwEntityModelDiagram(
  dataSourceId   number(10)   not null, /* foreign key to wwDataSources.id */
  name           varchar2(1024 char) not null,
  layoutData     clob         not null,
 constraint pk_wwEntityModelDiagram
        primary key (dataSourceId, name)  /* defined as databasekey */ )
/


comment on column wwEntityModelDiagram.dataSourceId IS 'foreign key to wwDataSources.id'
/


/* force an extent to be created in the table - to enable correct table handling on Oracle 11 */
alter table wwEntityModelDiagram  allocate extent
/

update wwVersion set versionStr='0.29'
/
