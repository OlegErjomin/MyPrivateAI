ALTER TABLE wwDataSources ADD analyzeOnStartup numeric(5,0) default 1 not null;
/

update wwVersion set versionStr='0.21'
/
