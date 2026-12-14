alter table wwResource add guid varchar2(40) not null
/

update wwResource set guid=id where guid is null
/

alter table wwResource DROP constraint pk_wwResource
/

alter table wwResource drop column id
/


ALTER TABLE wwEntityModelDiagram DROP CONSTRAINT wwEntityModelDiagram_2_ref
/
ALTER TABLE wwEntityModelDiagram DROP CONSTRAINT pk_wwEntityModelDiagram
/
ALTER TABLE wwEntityModelDiagram DROP COLUMN userId
/
DELETE FROM wwEntityModelDiagram
/
ALTER TABLE wwEntityModelDiagram ADD CONSTRAINT pk_wwEntityModelDiagram PRIMARY KEY CLUSTERED (dataSourceId) ON [PRIMARY]
/

update wwVersion set versionStr='0.19'
/
