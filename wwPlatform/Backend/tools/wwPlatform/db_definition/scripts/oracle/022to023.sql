create table wwSQLTests(
  Id             number(10)   not null,
  dataSourceId   number(10)   not null,
  AQL            clob         not null,
  SQL            clob         not null,
 constraint pk_wwSQLTests
        primary key (Id)  /* defined as databasekey */ )
/


update wwVersion set versionStr='0.23'
/
