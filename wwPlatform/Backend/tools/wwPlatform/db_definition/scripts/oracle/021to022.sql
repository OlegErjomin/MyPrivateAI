ALTER TABLE wwDataSources ADD serverType numeric(5,0) default 2 not null;
/

update wwVersion set versionStr='0.22'
/
