CREATE OR REPLACE procedure validateColumn(doIt in varchar2, tName IN varchar2, cName IN varchar2, cLength IN number, cNull In varchar2, cDefault IN varchar2)
 IS
  sqltext varchar(16000);
  aDataType varchar(100);
  aDataLength number;
  aDataPrecision number;
  aNullable varchar(100);
  aDataDefault varchar(1000);
  no_col EXCEPTION;    
cursor COL is
    select data_type, data_length, data_precision, nullable, data_default from user_tab_columns where table_name = upper(tName) and column_name = upper(cName);
BEGIN
  open Col;
  fetch Col into aDataType, aDataLength, aDataPrecision, aNullable, aDataDefault ;
  if Col%NOTFOUND then
       DBMS_OUTPUT.PUT_LINE('-- no data for '|| tName || '.' ||cName || ';');
  else
        if aDataLength < cLength and aDataType = 'VARCHAR2' then
            sqlText := 'alter table '|| tName || ' modify ' || cName || ' varchar2(' || to_char(cLength) || ')';
             DBMS_OUTPUT.PUT_LINE(sqltext|| ';');
             if doIt = 'Y' then
                execute immediate sqltext;
            end if;
        end if;
      
        if aDataPrecision < cLength and aDataType = 'NUMBER' then
          if cLength <= 10 then            
            sqlText := 'alter table '|| tName || ' modify ' || cName || ' number(' || to_char(cLength) || ')';
          else
            if cLength = 20 then
              sqlText := 'alter table '|| tName || ' modify ' || cName || ' number(20,5)';
            else
              sqlText := '-';
            end if;
          end if;
           if sqlText <> '-' then
             DBMS_OUTPUT.PUT_LINE(sqltext|| ';');
             if doIt = 'Y' then
               execute immediate sqltext;
            end if;
          end if;
      end if;
      
        if aNullable <> cNull then
            if cNull = 'Y' then
                sqlText := 'alter table '|| tName || ' modify ' || cName || ' null';
            else
                sqlText := 'alter table '|| tName || ' modify ' || cName || ' not null';
            end if;
             DBMS_OUTPUT.PUT_LINE(sqltext|| ';');
             if doIt = 'Y' then
                execute immediate sqltext;
            end if;
      end if;
        
      if aDataDefault is null and  cDefault is not null  then
          if lower(cDefault) <> 'null' then
            if aDataType = 'VARCHAR2' or aDataType = 'CLOB'  then
                sqlText := 'alter table '|| tName || ' modify ' || cName || ' default '''||cDefault ||'''';
            else
                sqlText := 'alter table '|| tName || ' modify ' || cName || ' default '||cDefault ||'';
            end if;            
             DBMS_OUTPUT.PUT_LINE(sqltext|| ';');
             if doIt = 'Y' then
                execute immediate sqltext;
            end if;
          end if;
         end if;
      
      if aDataDefault is not null and cDefault is null  then
          if lower(aDataDefault) <> 'null' then
            sqlText := 'alter table '|| tName || ' modify ' || cName || ' default null';
             DBMS_OUTPUT.PUT_LINE(sqltext|| ';');
                 if doIt = 'Y' then
                    execute immediate sqltext;
                end if;
            end if;
      end if;
      
      if aDataDefault is not null and cDefault is not null  then
        if aDataDefault <> cDefault then
            if aDataType = 'VARCHAR2'  or aDataType = 'CLOB'  then
                if aDataDefault = ''''|| cDefault ||'''' then
                    sqlText := '-';
                else
                    sqlText := 'alter table '|| tName || ' modify ' || cName || ' default '''||cDefault ||'''';
                end if;
            else
                    sqlText := 'alter table '|| tName || ' modify ' || cName || ' default '||cDefault ||'';
            end if;            
            if sqlText <> '-' then
                DBMS_OUTPUT.PUT_LINE(sqltext|| ';');
                if doIt = 'Y' then
                    execute immediate sqltext;
                end if;
            end if;
         end if;
      end if;
      end if;
    
  close Col;
  END;
/

CREATE OR REPLACE PROCEDURE update_database(cDoIt in varchar2) IS
begin
--    validateColumn(cDoIt, 'wwVersion','versionStr', 10, 'N', null);
--    validateColumn(cDoIt, 'wwEntityModel','data', 0, 'N', null);
--    validateColumn(cDoIt, 'wwUsers','loweredLogin', 100, 'N', null);
--    validateColumn(cDoIt, 'wwUsers','displayName', 100, 'N', null);
--    validateColumn(cDoIt, 'wwUsers','loweredEmail', 100, 'N', null);
--    validateColumn(cDoIt, 'wwUsers','password', 255, 'N', null);
--    validateColumn(cDoIt, 'wwUsers','tokenForPWReset', 100, 'Y', null);
--    validateColumn(cDoIt, 'wwUsers','objectGUID', 36, 'Y', null);
--    validateColumn(cDoIt, 'wwTheme','name', 100, 'N', null);
--    validateColumn(cDoIt, 'wwTheme','data', 0, 'N', null);
--    validateColumn(cDoIt, 'wwUserGroups','name', 100, 'N', null);
--    validateColumn(cDoIt, 'wwUserGroups','description', 255, 'N', null);
--    validateColumn(cDoIt, 'wwDirPermissionsDef','description', 20, 'N', null);
--    validateColumn(cDoIt, 'wwDBTableCounters','TableName', 30, 'N', null);
--    validateColumn(cDoIt, 'wwRoles','name', 100, 'N', null);
--    validateColumn(cDoIt, 'wwUserTokenStore','userToken', 22, 'N', null);
--    validateColumn(cDoIt, 'wwStateStorage','data', 0, 'N', null);
--    validateColumn(cDoIt, 'wwDirTree','name', 100, 'N', null);
--    validateColumn(cDoIt, 'wwWorkspaces','name', 100, 'N', null);
--    validateColumn(cDoIt, 'wwWorkspaces','data', 0, 'N', null);
--    validateColumn(cDoIt, 'wwWorkspaces','idguid', 36, 'N', null);
--    validateColumn(cDoIt, 'wwWorkSpaceFavorites','name', 100, 'N', null);
--    validateColumn(cDoIt, 'wwWidgetTemplates','name', 100, 'N', null);
--    validateColumn(cDoIt, 'wwWidgetTemplates','data', 0, 'N', null);
--    validateColumn(cDoIt, 'wwImages','name', 255, 'N', null);
--    validateColumn(cDoIt, 'wwImages','prefix', 1024, 'N', null);
--    validateColumn(cDoIt, 'wwImages','mime', 50, 'N', null);
--    validateColumn(cDoIt, 'wwAppSettings','name', 100, 'N', null);
--    validateColumn(cDoIt, 'wwAppSettings','JSONValue', 0, 'N', null);
--    validateColumn(cDoIt, 'wwAppSettings','EnvVarName', 255, 'Y', null);
--    validateColumn(cDoIt, 'wwDataPermissions','aql', 0, 'Y', null);
--    validateColumn(cDoIt, 'wwDataPermissionsDef','entity', 100, 'N', null);
--    validateColumn(cDoIt, 'wwDataPermissionsDef','title', 100, 'Y', null);
--    validateColumn(cDoIt, 'wwDataPermissionsDef','dataFilter', 0, 'Y', null);
--    validateColumn(cDoIt, 'wwNewDevices','Fingerprint', 0, 'N', null);
--    validateColumn(cDoIt, 'wwNewDevices','Token', 0, 'Y', null);
--    validateColumn(cDoIt, 'wwNewDevices','DeviceName', 0, 'N', null);
--    validateColumn(cDoIt, 'wwDataSources','Name', 100, 'N', null);
--    validateColumn(cDoIt, 'wwDataSources','ConnectionString', 0, 'N', null);
--    validateColumn(cDoIt, 'wwDataSources','TimeZone', 0, 'N', null);
--    validateColumn(cDoIt, 'wwResource','guid', 40, 'N', null);
--    validateColumn(cDoIt, 'wwResource','Name', 255, 'N', null);
--    validateColumn(cDoIt, 'wwResource','MimeType', 100, 'Y', null);
--    validateColumn(cDoIt, 'wwEntityModelDiagram','name', 1024, 'N', null);
--    validateColumn(cDoIt, 'wwEntityModelDiagram','layoutData', 0, 'N', null);
--    validateColumn(cDoIt, 'wwSQLTests','AQL', 0, 'N', null);
--    validateColumn(cDoIt, 'wwSQLTests','SQL', 0, 'N', null);
--    validateColumn(cDoIt, 'wwSQLTestsParmValues','ParamValueList', 0, 'N', null);
--    validateColumn(cDoIt, 'wwStatAQL','AQL', 0, 'N', null);
--    validateColumn(cDoIt, 'wwStatAQL','Hash', 30, 'N', null);
--    validateColumn(cDoIt, 'wwStatSQL','SQL', 0, 'N', null);
--    validateColumn(cDoIt, 'wwStatSQL','Hash', 30, 'N', null);
--    validateColumn(cDoIt, 'wwStatParams','Params', 0, 'N', null);
--    validateColumn(cDoIt, 'wwStatParams','Hash', 30, 'N', null);
--    validateColumn(cDoIt, 'wwStatErrors','Error', 1024, 'N', null);
--    validateColumn(cDoIt, 'wwExport','Name', 1024, 'N', null);
--    validateColumn(cDoIt, 'wwExport','ExportContent', 0, 'N', null);
--    validateColumn(cDoIt, 'wwSessionStore','authSourceId', 255, 'Y', null);
--    validateColumn(cDoIt, 'wwSessionStore','samlSessionIndex', 50, 'Y', null);
--    validateColumn(cDoIt, 'wwSessionStore','samlSubject', 255, 'Y', null);
--    validateColumn(cDoIt, 'wwSessionStore','oidTokens', 4000, 'Y', null);
--    validateColumn(cDoIt, 'wwSessionStore','refreshToken', 64, 'N', null);
--    validateColumn(cDoIt, 'wwSessionStore','prevRefreshToken', 64, 'Y', null);
end;
/
set serveroutput on size 60000
exec update_database('N');
-- use 'Y' for immidate changes
