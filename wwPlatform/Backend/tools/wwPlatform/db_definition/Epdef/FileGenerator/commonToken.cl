/*****************************************************************************

                        Copyright ©

******************************************************************************/
class commonToken
    open core

constants
    replaceTag: string = "##tag##". % inserted to prevent double replace field: propertytype : ((FIELDNAME)) -> (propertytype) -> integer

    vSKIPLINE: string = "(SKIPLINE)".

constants
     prologTokenList:string* = ["end", "properties"].

      fDatabase: string  = "DATABASE". % Oracle or MsSqlServer
      fGroup : string  = "GROUP".
      fObject: string  = "OBJECT".
      fTableName: string  = "TABLENAME".
      fVirtualObject: string  = "VIRTUAL".

      dotLower: string  = ".LOWER". % GroupMember -> groupmember
      dotUpper: string  = ".UPPER".   % % GroupMember -> GROUPMEMBER
      dotInitCap: string  = ".INITCAP". % groupMember -> GroupMember
      dotLowerCap: string  = ".LOWERCAP". % GroupMember -> groupMember

% system
    vDBVERSION : string = "DBVERSION".
    vDBCOMMENT : string = "DBCOMMENT".

% Database
    vDatabasename : string = "DATABASENAME".

% group
    vGROUPNAME : string = "GROUPNAME".
    vGROUPDESCRIPTION : string = "GROUPDESCRIPTION".

%object
    vRESPONSIBLE: string = "RESPONSIBLE".
    vOBJECTNAME : string = "OBJECTNAME".
    vOBJECTCOMMENT : string = "OBJECTCOMMENT".
    vOBJECTCOMMENTLINES : string = "OBJECTCOMMENTLINES".
    vMETATABLENAME : string = "METATABLENAME".
    vTABLENAME : string = "TABLENAME".
    vHasVariantField : string = "HasVariantField".
    vHasNotVariantField : string = "HasNotVariantField".
    vHasInterval : string = "HasInterval".
    vHasNotInterval : string = "HasNotInterval".
    vHasIntervalLength : string = "HasIntervalLength".
    vHasNotIntervalLength : string = "HasNotIntervalLength".
    vIntervalIsReadOnly : string = "IntervalIsReadOnly".
    vIntervalIsNotReadOnly : string = "IntervalIsNotReadOnly".
    vIntervalFromField : string = "IntervalFromField".
    vIntervalToField : string = "IntervalToField".
    vIntervalFromOffsetType : string = "IntervalFromOffsetType".
    vIntervalToOffsetType : string = "IntervalToOffsetType".
    vIntervalMaxLength: string = "IntervalMaxLength".
    vPrologIntervalFromField : string = "PrologIntervalFromField".
    vPrologIntervalToField : string = "PrologIntervalToField".
    vIntervalOffsetType : string = "IntervalOffsetType".
    vFIELDCOUNT : string = "FIELDCOUNT".
    vHASPPLIST: string = "HASPPLIST".

% virtualobject
    vVIRTUALOBJECTNAME : string = "VIRTUALOBJECTNAME".
    vIsVirtualObject : string = "IsVirtualObject".
    vIsNotVirtualObject : string = "IsNotVirtualObject".

% localtable
    vLOCALTABLENAME : string = "LOCALTABLENAME".
    vIsLocalTable : string = "IsLocalTable".
    vIsNotLocalTable : string = "IsNotLocalTable".
    vIsObjectList: string = "IsObjectList".
    vIsNotObjectList: string = "IsNotObjectList".
    vIsAnyObjectList: string = "IsAnyObjectList".
    vIsNotAnyObjectList: string = "IsNotAnyObjectList".
    vListObjectName : string = "LISTOBJECTNAME".
    vFUNCTORNAME : string = "FUNCTORNAME".

% list
    vIsListField : string = "IsListField".
    vIsNotListField : string = "IsNotListField".
    vLISTPROLOGTYPE: string =  "LISTPROLOGTYPE".
    vLISTELEMPROLOGTYPE: string =  "LISTELEMPROLOGTYPE".

% set
    vIsSetField : string = "IsSetField".
    vIsNotSetField : string = "IsNotSetField".
    vSETPROLOGTYPE: string =  "SETPROLOGTYPE".
    vSETELEMPROLOGTYPE: string =  "SETELEMPROLOGTYPE".

% domain
    vDOMAINNAME : string = "DOMAINNAME".
    vIsDomain : string = "IsDomain".
    vIsNotDomain : string = "IsNotDomain".
    vIsDomainConvert : string = "IsDomainConvert".
    vIsNotDomainConvert : string = "IsNotDomainConvert".

% field
    vFIELDNAME : string = "FIELDNAME".
    vPROLOGFIELDNAME : string = "PROLOGFIELDNAME".
    vFIELDCOMMENT : string = "FIELDCOMMENT".
    vVALUETYPE : string = "VALUETYPE".
    vMETATYPE : string = "METATYPE".
    vVALUEFUNCTOR : string = "VALUEFUNCTOR".
    vTODOMAINFUNCTION : string = "TODOMAINFUNCTION".
    vTOVALUEFUNCTION : string = "TODOMAINFUNCTION".
    vDEFAULT : string = "DEFAULT".
    vFIELDENUMNAME : string = "FIELDENUMNAME".
    vFIELDLOCALTABLENAME : string = "FIELDLOCALTABLENAME".
    vFIELDDOMAINNAME : string = "FIELDDOMAINNAME".
    vFIELDDOMAINNAMECLASSNAME : string = "FIELDDOMAINNAMECLASSNAME".
    vQUALIFIEDFIELDDOMAINNAME : string = "QUALIFIEDFIELDDOMAINNAME".
    vFIELDSEQUENCENAME : string = "FIELDSEQUENCENAME".
    vFIELDFUNCTIONNAME : string = "FIELDFUNCTIONNAME".
    vIsInterval : string = "ISINTERVAL".
    vIsNotInterval : string = "ISNOTINTERVAL".
    vIntervalStartField : string = "IntervalStartField".
    vIntervalEndField : string = "IntervalEndField".

    vSLICETYPE : string = "SLICETYPE".
    vSLICEFIELDTYPE : string = "SLICEFIELDTYPE".
    vSLICESUFFIX : string = "SLICESUFFIX".
    vPROPERTYTYPE : string = "PROPERTYTYPE".
    vPROLOGTYPENAME : string = "PROLOGTYPENAME".  % Integer, String, Real
    vFULLPROPERTYTYPE : string = "FULLPROPERTYTYPE".
    vFULLPROPERTYTYPEComment : string = "FULLPROPERTYTYPECOMMENT".
    vFIELDTYPE : string = "FIELDTYPE". %

    vSLICEINDEX: string = "SLICEINDEX". % 1.based index
    vINDEX : string = "INDEX". % 1.based index
    vINDEX0 : string = "INDEX0". % 0.base dindex

    vIsKey : string = "IsKey". %
    vIsVirtual : string = "IsEnum".
    vIsNotVirtual : string = "IsNotEnum".
    vIsEnum : string = "IsEnum".
    vIsNotEnum : string = "IsNotEnum".
    vIsNotKey : string = "IsNotKey". %
    vIsSequence : string = "IsSequence". %
    vIsNotSequence : string = "IsNotSequence". %
    vIsFunction : string = "IsFunction". %
    vIsNotFunction : string = "IsNotFunction". %
    vIsAutomatic : string = "IsAutomatic". % field is either sequence or function
    vIsNotAutomatic : string = "IsNotAutomatic". %
    vIsFollow : string = "IsFollow". %
    vIsNotFollow : string = "IsNotFollow". %
    vIsForeignKey : string = "IsForeignKey". %
    vIsNotForeignKey : string = "IsNotForeignKey". %
    vIsForeignKeyWithNull : string = "IsForeignKeyWithNull". %
    vIsNotForeignKeyWithNull : string = "IsNotForeignKeyWithNull". %
    vHasDefault : string = "HasDefault". %
    vHasDefaultEx : string = "HasDefaultEx". % default
    vHasNotDefaultEx : string = "HasNotDefaultEx". % default or function
    vHasNotDefault : string = "HasNotDefault". %
    vIsStringEncoded : string = "IsStringEncoded". %
    vIsNotStringEncoded : string = "IsNotStringEncoded". %
    vIsString : string = "IsString". %
    vIsNotString : string = "IsNotString". %
    vIsMandatory : string = "IsMandatory". %
    vIsNotMandatory : string = "IsNotMandatory". %
    vIsDate : string = "IsDate". %
    vIsNotDate : string = "IsNotDate". %
    vIsFather : string = "IsFather". %
    vIsNotFather : string = "IsNotFather". %
    vIsDateTimeField : string = "IsDateTimeField". %
    vIsNotDateTimeField : string = "IsNotDateTimeField". %

% references
    vWithNull : string = "WithNull". %
    vNotWithNull : string = "NotWithNull". %
    vWithTime: string = "WithTime".
    vNotWithTime: string = "NotWithTime".
    vWithObject : string = "WithObject". %
    vNotWithObject : string = "NotWithObject". %
    vTIMEFIELD : string = "TIMEFIELD".
    vTIMEFIELDFROM : string = "TIMEFIELDFROM".
    vTIMEFIELDTO : string = "TIMEFIELDTO".
    vFOREIGNPROLOGNAME : string = "FOREIGNPROLOGNAME".
    vFOREIGNTABLENAME : string = "FOREIGNTABLENAME".
    vFOREIGNOBJECTNAME : string = "FOREIGNOBJECTNAME".

    vFOREIGNFIELDNAME : string = "FOREIGNFIELDNAME".

    vDBNAME : string = "DBNAME". % only relevant if database is known

% index
    vINDEXNAME : string = "INDEXNAME".
    vINDEXTABLENAME : string = "INDEXTABLENAME".

% indexfield
    vINDEXFIELDNAME : string = "INDEXFIELDNAME".
    vDBINDEXFIELDNAME : string = "DBINDEXFIELDNAME".
% enum
    vENUMNAME : string = "ENUMNAME".
    vENUMCOMMENT : string = "ENUMCOMMENT".

% prologProperty
    vPPNAME : string = "PPNAME".
    vPPTYPE : string = "PPTYPE".
    vPPTABLELIST: string = "PPTABLELIST".
    vPPCOMMENT : string = "PPCOMMENT".
    vPPPROPERTYLIST : string = "PPPROPERTYLIST".

% enumfield
    vENUMFIELDNAME : string = "ENUMFIELDNAME".
    vENUMFIELDNAMEVALUE : string = "ENUMFIELDNAMEVALUE".
    vENUMFIELDTEXT : string = "ENUMFIELDTEXT".
    vENUMFIELDCOMMENT : string = "ENUMFIELDCOMMENT".

% (LOOP:<token>:<Constraints>:<Delimiter>)
%    token with (no _) loop_arg = group_; object_; table_;  field_;allField_;virtualfield_;enum_ ;enumelement_;index_;pkindex_;indexfield_.
% <Constraints> is a commadelimited list. if not empty, the group, table or field must defined this property
% delim is printed between the loop body

% \c at the end of the line escapes the newline

%% LOOP
    vLoopPrefix : string = "(LOOP:".
    vLoopToken : string = "LOOP".
    vEndLoopLine : string = "(ENDLOOP)".

%% IF ELSE ENDIF
    vIfPrefix : string = "(IF:".
    vIfToken : string = "IF".
    vElseIfPrefix : string = "(ELSEIF:".
    vElseIfToken : string = "ELSEIF".
    vElseLine : string = "(ELSE)".
    vEndIFLine : string = "(ENDIF)".


predicates
    doReplaceString:(iToken::varSet, string Source) -> string.
    doReplaceFilenameString:(string Name, string Value, string Source) -> string.

   makeExtentedProperties: (string * Properties, iToken::varSet) -> string*.
end class commonToken