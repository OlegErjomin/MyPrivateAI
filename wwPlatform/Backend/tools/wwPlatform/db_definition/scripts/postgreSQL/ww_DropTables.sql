/*
  PostgreSQL version of ww_DropTables.sql (converted from the MS-SQL version)
  Ordered so that referencing tables are dropped before the tables they reference
  (the original drops wwUsers before wwStatistics and wwSessionStore, which reference it).
  Identity sequences are dropped together with their tables.
*/

DROP TABLE IF EXISTS wwVersion;
DROP TABLE IF EXISTS wwEntityModel;
DROP TABLE IF EXISTS wwTheme;
DROP TABLE IF EXISTS wwRoles;
DROP TABLE IF EXISTS wwDirPermissions;
DROP TABLE IF EXISTS wwUserTokenStore;
DROP TABLE IF EXISTS wwStateStorage;
DROP TABLE IF EXISTS wwWorkSpaceHomeDir;
DROP TABLE IF EXISTS wwWorkSpaceFavorites;
DROP TABLE IF EXISTS wwWorkSpaceRecent;
DROP TABLE IF EXISTS wwWidgetTemplates;
DROP TABLE IF EXISTS wwWorkspaces;
DROP TABLE IF EXISTS wwImages;
DROP TABLE IF EXISTS wwAppSettings;
DROP TABLE IF EXISTS wwAppPermissions;
DROP TABLE IF EXISTS wwDBTableCounters;
DROP TABLE IF EXISTS wwDirPermissionsDef;
DROP TABLE IF EXISTS wwDataPermissions;
DROP TABLE IF EXISTS wwDataPermissionsDef;
DROP TABLE IF EXISTS wwEntityModelDiagram;
DROP TABLE IF EXISTS wwDataSources;
DROP TABLE IF EXISTS wwUserGroupMembers;
DROP TABLE IF EXISTS wwUserGroups;
DROP TABLE IF EXISTS wwResource;
DROP TABLE IF EXISTS wwDirTree;
DROP TABLE IF EXISTS wwSessionStore;
DROP TABLE IF EXISTS wwStatistics;
DROP TABLE IF EXISTS wwUsers;
DROP TABLE IF EXISTS wwWSUsage;
DROP TABLE IF EXISTS wwSQLTestsParmValues;
DROP TABLE IF EXISTS wwSQLTests;
DROP TABLE IF EXISTS wwNewDevices;
DROP TABLE IF EXISTS wwStatAQL;
DROP TABLE IF EXISTS wwStatSQL;
DROP TABLE IF EXISTS wwStatErrors;
DROP TABLE IF EXISTS wwStatParams;
DROP TABLE IF EXISTS wwExport;
DROP FUNCTION IF EXISTS EnumeratedDaysfromTo(timestamp, timestamp);
