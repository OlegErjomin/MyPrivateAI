class ww_dataModelConstants


constants
    name_pdcDeleted = "pdcdeleted".
    name_pdcLasttrans = "pdclasttrans".
    name_pdcSession = "pdcsession".
    pdcFieldnameList : string * = [name_pdcDeleted, name_pdcLasttrans, name_pdcSession].

constants
    wwVersion : string = "035". %


domains
    databaseSequence = string.

% SYSTEMTABLES:
constants

% Leo:
% WWVERSION
    systable_wwVersion : string = "wwversion" [used].
    field_wwVersion_versionStr  : integer  = 1 [used].             /* string 10  mandatory */
    field_wwVersion_dataVersion  : integer  = 2 [used].            /* integer  default: 0 */
    name_wwVersion_versionStr ="versionstr" [used].
    name_wwVersion_dataVersion ="dataversion" [used].
    z_checksum_wwVersion__FOhOFxeyrYDTn0QIkB4Fw__2 : integer = 2 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwVersion_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwVersion_2 : integer = 2 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwVersion_versionStr_length : integer = 10 [used].


field_wwVersion_dataVersion_default : integer = 0 [used].
% Leo:
% WWENTITYMODEL
    systable_wwEntityModel : string = "wwentitymodel" [used].
    field_wwEntityModel_dataSourceId  : integer  = 1 [used].       /* integer    */
    field_wwEntityModel_data  : integer  = 2 [used].               /* string 0  mandatory */
    field_wwEntityModel_dateSaved  : integer  = 3 [used].          /* core::localTimeValue */
    field_wwEntityModel_updatedBy  : integer  = 4 [used].          /* integer  default:  foreign key to wwUsers.userId[nullable]*/
    name_wwEntityModel_dataSourceId ="datasourceid" [used].
    name_wwEntityModel_data ="data" [used].
    name_wwEntityModel_dateSaved ="datesaved" [used].
    name_wwEntityModel_updatedBy ="updatedby" [used].
    z_checksum_wwEntityModel__ap4WTwRgpuRuvBLImSvQ__4 : integer = 4 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwEntityModel_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwEntityModel_4 : integer = 4 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwEntityModel_data_length : integer = 0 [used].

% WWUSERS
    systable_wwUsers : string = "wwusers" [used].
    field_wwUsers_userId  : integer  = 1 [used].                   /* integer  identity("wwUsers") */
    field_wwUsers_loweredLogin  : integer  = 2 [used].             /* string 100  mandatory  loginname lowercase */
    field_wwUsers_displayName  : integer  = 3 [used].              /* string 100  mandatory */
    field_wwUsers_loweredEmail  : integer  = 4 [used].             /* string 100  mandatory */
    field_wwUsers_password  : integer  = 5 [used].                 /* string 255  mandatory */
    field_wwUsers_isActive  : integer  = 6 [used].                 /* integer  default: 1 */
    field_wwUsers_isLockedOut  : integer  = 7 [used].              /* integer  default: 0 */
    field_wwUsers_createDate  : integer  = 8 [used].               /* core::localTimeValue */
    field_wwUsers_lastLoginDate  : integer  = 9 [used].            /* core::localTimeValue */
    field_wwUsers_lastPasswordChangeDate  : integer  = 10 [used].  /* core::localTimeValue */
    field_wwUsers_lastLockoutDate  : integer  = 11 [used].         /* core::localTimeValue */
    field_wwUsers_failedPasswordAttemptCount  : integer  = 12 [used]. /* integer  default: 0 */
    field_wwUsers_timeStampPWReset  : integer  = 13 [used].        /* core::localTimeValue */
    field_wwUsers_tokenForPWReset  : integer  = 14 [used].         /* string 100 */
    field_wwUsers_lastAccessDate  : integer  = 15 [used].          /* core::localTimeValue */
    field_wwUsers_objectGUID  : integer  = 16 [used].              /* string 36  */
    field_wwUsers_algorithm  : integer  = 17 [used].               /* integer  default: 0 */
    name_wwUsers_userId ="userid" [used].
    name_wwUsers_loweredLogin ="loweredlogin" [used].
    name_wwUsers_displayName ="displayname" [used].
    name_wwUsers_loweredEmail ="loweredemail" [used].
    name_wwUsers_password ="password" [used].
    name_wwUsers_isActive ="isactive" [used].
    name_wwUsers_isLockedOut ="islockedout" [used].
    name_wwUsers_createDate ="createdate" [used].
    name_wwUsers_lastLoginDate ="lastlogindate" [used].
    name_wwUsers_lastPasswordChangeDate ="lastpasswordchangedate" [used].
    name_wwUsers_lastLockoutDate ="lastlockoutdate" [used].
    name_wwUsers_failedPasswordAttemptCount ="failedpasswordattemptcount" [used].
    name_wwUsers_timeStampPWReset ="timestamppwreset" [used].
    name_wwUsers_tokenForPWReset ="tokenforpwreset" [used].
    name_wwUsers_lastAccessDate ="lastaccessdate" [used].
    name_wwUsers_objectGUID ="objectguid" [used].
    name_wwUsers_algorithm ="algorithm" [used].
    z_checksum_wwUsers__TdylZySaGWjCVzuWk7kIZA__17 : integer = 17 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwUsers_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwUsers_17 : integer = 17 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwUsers_loweredLogin_length : integer = 100 [used].
    field_wwUsers_displayName_length : integer = 100 [used].
    field_wwUsers_loweredEmail_length : integer = 100 [used].
    field_wwUsers_password_length : integer = 255 [used].
    field_wwUsers_tokenForPWReset_length : integer = 100 [used].
    field_wwUsers_objectGUID_length : integer = 36 [used].


field_wwUsers_isActive_default : integer = 1 [used].
field_wwUsers_isLockedOut_default : integer = 0 [used].
field_wwUsers_failedPasswordAttemptCount_default : integer = 0 [used].
field_wwUsers_algorithm_default : integer = 0 [used].
% WWTHEME
    systable_wwTheme : string = "wwtheme" [used].
    field_wwTheme_id  : integer  = 1 [used].                       /* integer  identity("wwTheme") */
    field_wwTheme_name  : integer  = 2 [used].                     /* string 100  mandatory  systemuniqueue - fixed by making name primary key */
    field_wwTheme_data  : integer  = 3 [used].                     /* string 0  mandatory */
    field_wwTheme_whenUpdated  : integer  = 4 [used].              /* core::localTimeValue */
    field_wwTheme_updatedBy  : integer  = 5 [used].                /* integer  default:  foreign key to wwUsers.userId[nullable]*/
    name_wwTheme_id ="id" [used].
    name_wwTheme_name ="name" [used].
    name_wwTheme_data ="data" [used].
    name_wwTheme_whenUpdated ="whenupdated" [used].
    name_wwTheme_updatedBy ="updatedby" [used].
    z_checksum_wwTheme__IVhF5fmafSmThdDzeaGEMw__5 : integer = 5 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwTheme_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwTheme_5 : integer = 5 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwTheme_name_length : integer = 100 [used].
    field_wwTheme_data_length : integer = 0 [used].

% WWUSERGROUPS
    systable_wwUserGroups : string = "wwusergroups" [used].
    field_wwUserGroups_id  : integer  = 1 [used].                  /* integer  identity("wwUserGroups") */
    field_wwUserGroups_owner  : integer  = 2 [used].               /* integer  default:  foreign key to wwUsers.userId*/
    field_wwUserGroups_name  : integer  = 3 [used].                /* string 100  mandatory */
    field_wwUserGroups_description  : integer  = 4 [used].         /* string 255  mandatory */
    name_wwUserGroups_id ="id" [used].
    name_wwUserGroups_owner ="owner" [used].
    name_wwUserGroups_name ="name" [used].
    name_wwUserGroups_description ="description" [used].
    z_checksum_wwUserGroups__XKg5HZ9gSNdhXoJbyiBCw__4 : integer = 4 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwUserGroups_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwUserGroups_4 : integer = 4 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwUserGroups_name_length : integer = 100 [used].
    field_wwUserGroups_description_length : integer = 255 [used].

% WWUSERGROUPMEMBERS
    systable_wwUserGroupMembers : string = "wwusergroupmembers" [used].
    field_wwUserGroupMembers_groupId  : integer  = 1 [used].       /* integer  default:  foreign key to wwUserGroups.id*/
    field_wwUserGroupMembers_groupOrUserID  : integer  = 2 [used]. /* integer     what is this */
    name_wwUserGroupMembers_groupId ="groupid" [used].
    name_wwUserGroupMembers_groupOrUserID ="grouporuserid" [used].
    z_checksum_wwUserGroupMembers__laNGmWh4fhRUp2aJ5jX1TQ__2 : integer = 2 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwUserGroupMembers_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwUserGroupMembers_2 : integer = 2 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

% WWDIRPERMISSIONSDEF
    systable_wwDirPermissionsDef : string = "wwdirpermissionsdef" [used].
    field_wwDirPermissionsDef_id  : integer  = 1 [used].           /* integer    */
    field_wwDirPermissionsDef_description  : integer  = 2 [used].  /* string 20  mandatory */
    name_wwDirPermissionsDef_id ="id" [used].
    name_wwDirPermissionsDef_description ="description" [used].
    z_checksum_wwDirPermissionsDef__G3nlTF4ZepRsYZR9EEKGYQ__2 : integer = 2 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwDirPermissionsDef_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwDirPermissionsDef_2 : integer = 2 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwDirPermissionsDef_description_length : integer = 20 [used].

% WWDBTABLECOUNTERS
    systable_wwDBTableCounters : string = "wwdbtablecounters" [used].
    field_wwDBTableCounters_TableName  : integer  = 1 [used].      /* string 30  mandatory */
    field_wwDBTableCounters_counter  : integer  = 2 [used].        /* integer    */
    name_wwDBTableCounters_TableName ="tablename" [used].
    name_wwDBTableCounters_counter ="counter" [used].
    z_checksum_wwDBTableCounters__cbgrTXrPlsCcf7pos3YH3Q__2 : integer = 2 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwDBTableCounters_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwDBTableCounters_2 : integer = 2 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwDBTableCounters_TableName_length : integer = 30 [used].

% Table for Enum of the Roles
% WWROLES
    systable_wwRoles : string = "wwroles" [used].
    field_wwRoles_id  : integer  = 1 [used].                       /* integer    */
    field_wwRoles_name  : integer  = 2 [used].                     /* string 100  mandatory */
    field_wwRoles_permissions  : integer  = 3 [used].              /* integer     ?*/
    name_wwRoles_id ="id" [used].
    name_wwRoles_name ="name" [used].
    name_wwRoles_permissions ="permissions" [used].
    z_checksum_wwRoles__s1e6cVVcsXoY2TcqXTA__3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwRoles_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwRoles_3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwRoles_name_length : integer = 100 [used].

% WWDIRPERMISSIONS
    systable_wwDirPermissions : string = "wwdirpermissions" [used].
    field_wwDirPermissions_userID  : integer  = 1 [used].          /* integer    */
    field_wwDirPermissions_dirID  : integer  = 2 [used].           /* integer    */
    field_wwDirPermissions_permissionsAdded  : integer  = 3 [used]. /* integer    */
    field_wwDirPermissions_permissionsDenied  : integer  = 4 [used]. /* integer    */
    name_wwDirPermissions_userID ="userid" [used].
    name_wwDirPermissions_dirID ="dirid" [used].
    name_wwDirPermissions_permissionsAdded ="permissionsadded" [used].
    name_wwDirPermissions_permissionsDenied ="permissionsdenied" [used].
    z_checksum_wwDirPermissions__9AlcjYuKxmIBfGOUUvUUew__4 : integer = 4 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwDirPermissions_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwDirPermissions_4 : integer = 4 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

% WWUSERTOKENSTORE
    systable_wwUserTokenStore : string = "wwusertokenstore" [used].
    field_wwUserTokenStore_userToken  : integer  = 1 [used].       /* string 22  mandatory */
    field_wwUserTokenStore_lastUsed  : integer  = 2 [used].        /* core::localTimeValue */
    field_wwUserTokenStore_userID  : integer  = 3 [used].          /* integer  default:  foreign key to wwUsers.userId*/
    name_wwUserTokenStore_userToken ="usertoken" [used].
    name_wwUserTokenStore_lastUsed ="lastused" [used].
    name_wwUserTokenStore_userID ="userid" [used].
    z_checksum_wwUserTokenStore__wruX2EY1yr3sHCSTtpF9w__3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwUserTokenStore_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwUserTokenStore_3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwUserTokenStore_userToken_length : integer = 22 [used].

% WWSTATESTORAGE
    systable_wwStateStorage : string = "wwstatestorage" [used].
    field_wwStateStorage_id  : integer  = 1 [used].                /* integer  identity("wwStateStorage") */
    field_wwStateStorage_data  : integer  = 2 [used].              /* string 0  mandatory */
    field_wwStateStorage_dateReferred  : integer  = 3 [used].      /* core::localTimeValue */
    name_wwStateStorage_id ="id" [used].
    name_wwStateStorage_data ="data" [used].
    name_wwStateStorage_dateReferred ="datereferred" [used].
    z_checksum_wwStateStorage__oyOD6EpLaEPHeJC2f3Cwg__3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwStateStorage_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwStateStorage_3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwStateStorage_data_length : integer = 0 [used].

% WWDIRTREE
    systable_wwDirTree : string = "wwdirtree" [used].
    field_wwDirTree_dirID  : integer  = 1 [used].                  /* integer  identity("wwDirTree") */
    field_wwDirTree_name  : integer  = 2 [used].                   /* string 100  mandatory */
    field_wwDirTree_parent  : integer  = 3 [used].                 /* integer    */
    field_wwDirTree_owner  : integer  = 4 [used].                  /* integer  default:  foreign key to wwUsers.userId*/
    name_wwDirTree_dirID ="dirid" [used].
    name_wwDirTree_name ="name" [used].
    name_wwDirTree_parent ="parent" [used].
    name_wwDirTree_owner ="owner" [used].
    z_checksum_wwDirTree__EbKozVEVY3qB6TbyAHhsVQ__4 : integer = 4 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwDirTree_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwDirTree_4 : integer = 4 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwDirTree_name_length : integer = 100 [used].

% WWWORKSPACES
    systable_wwWorkspaces : string = "wwworkspaces" [used].
    field_wwWorkspaces_wSID  : integer  = 1 [used].                /* integer  identity("wwWorkspaces") */
    field_wwWorkspaces_dirID  : integer  = 2 [used].               /* integer  default:  foreign key to wwDirTree.dirId*/
    field_wwWorkspaces_name  : integer  = 3 [used].                /* string 100  mandatory */
    field_wwWorkspaces_data  : integer  = 4 [used].                /* string 0  mandatory */
    field_wwWorkspaces_owner  : integer  = 5 [used].               /* integer  default:  foreign key to wwUsers.userId*/
    field_wwWorkspaces_dateCreated  : integer  = 6 [used].         /* core::localTimeValue */
    field_wwWorkspaces_dateUpdated  : integer  = 7 [used].         /* core::localTimeValue */
    field_wwWorkspaces_updatedBy  : integer  = 8 [used].           /* integer  default:  foreign key to wwUsers.userId[nullable]*/
    field_wwWorkspaces_idguid  : integer  = 9 [used].              /* string 36  mandatory */
    name_wwWorkspaces_wSID ="wsid" [used].
    name_wwWorkspaces_dirID ="dirid" [used].
    name_wwWorkspaces_name ="name" [used].
    name_wwWorkspaces_data ="data" [used].
    name_wwWorkspaces_owner ="owner" [used].
    name_wwWorkspaces_dateCreated ="datecreated" [used].
    name_wwWorkspaces_dateUpdated ="dateupdated" [used].
    name_wwWorkspaces_updatedBy ="updatedby" [used].
    name_wwWorkspaces_idguid ="idguid" [used].
    z_checksum_wwWorkspaces__KQO0hUd09QmeMr3lsrq4Q__9 : integer = 9 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwWorkspaces_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwWorkspaces_9 : integer = 9 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwWorkspaces_name_length : integer = 100 [used].
    field_wwWorkspaces_data_length : integer = 0 [used].
    field_wwWorkspaces_idguid_length : integer = 36 [used].

% WWWORKSPACEFAVORITES
    systable_wwWorkSpaceFavorites : string = "wwworkspacefavorites" [used].
    field_wwWorkSpaceFavorites_userID  : integer  = 1 [used].      /* integer  default:  foreign key to wwUsers.userId*/
    field_wwWorkSpaceFavorites_wSID  : integer  = 2 [used].        /* integer  default:  foreign key to wwWorkspaces.WSID*/
    field_wwWorkSpaceFavorites_name  : integer  = 3 [used].        /* string 100  mandatory */
    name_wwWorkSpaceFavorites_userID ="userid" [used].
    name_wwWorkSpaceFavorites_wSID ="wsid" [used].
    name_wwWorkSpaceFavorites_name ="name" [used].
    z_checksum_wwWorkSpaceFavorites__FOchv7Zs3enF1Jlj8gUh5A__3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwWorkSpaceFavorites_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwWorkSpaceFavorites_3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwWorkSpaceFavorites_name_length : integer = 100 [used].

% WWWORKSPACEHOMEDIR
    systable_wwWorkSpaceHomeDir : string = "wwworkspacehomedir" [used].
    field_wwWorkSpaceHomeDir_userID  : integer  = 1 [used].        /* integer  default:  foreign key to wwUsers.userId*/
    field_wwWorkSpaceHomeDir_dirID  : integer  = 2 [used].         /* integer  default:  foreign key to wwDirTree.dirId*/
    name_wwWorkSpaceHomeDir_userID ="userid" [used].
    name_wwWorkSpaceHomeDir_dirID ="dirid" [used].
    z_checksum_wwWorkSpaceHomeDir__dSWlKUVmJ0bzgaLCdvUKg__2 : integer = 2 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwWorkSpaceHomeDir_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwWorkSpaceHomeDir_2 : integer = 2 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

% WWWORKSPACERECENT
    systable_wwWorkSpaceRecent : string = "wwworkspacerecent" [used].
    field_wwWorkSpaceRecent_userID  : integer  = 1 [used].         /* integer  default:  foreign key to wwUsers.userId*/
    field_wwWorkSpaceRecent_wSID  : integer  = 2 [used].           /* integer  default:  foreign key to wwWorkspaces.WSID*/
    field_wwWorkSpaceRecent_timeAccessed  : integer  = 3 [used].   /* core::localTimeValue */
    name_wwWorkSpaceRecent_userID ="userid" [used].
    name_wwWorkSpaceRecent_wSID ="wsid" [used].
    name_wwWorkSpaceRecent_timeAccessed ="timeaccessed" [used].
    z_checksum_wwWorkSpaceRecent__976i5kfpetEUIbMSV6CUg__3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwWorkSpaceRecent_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwWorkSpaceRecent_3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

% WWWIDGETTEMPLATES
    systable_wwWidgetTemplates : string = "wwwidgettemplates" [used].
    field_wwWidgetTemplates_wTId  : integer  = 1 [used].           /* integer  identity("wwWidgetTemplates")  START WITH 1000 IGNORED */
    field_wwWidgetTemplates_dirID  : integer  = 2 [used].          /* integer  default:  foreign key to wwDirTree.dirId*/
    field_wwWidgetTemplates_name  : integer  = 3 [used].           /* string 100  mandatory */
    field_wwWidgetTemplates_data  : integer  = 4 [used].           /* string 0  mandatory */
    field_wwWidgetTemplates_owner  : integer  = 5 [used].          /* integer  default:  foreign key to wwUsers.userId*/
    name_wwWidgetTemplates_wTId ="wtid" [used].
    name_wwWidgetTemplates_dirID ="dirid" [used].
    name_wwWidgetTemplates_name ="name" [used].
    name_wwWidgetTemplates_data ="data" [used].
    name_wwWidgetTemplates_owner ="owner" [used].
    z_checksum_wwWidgetTemplates__OP8WFweyizPkhXZ3c3nhow__5 : integer = 5 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwWidgetTemplates_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwWidgetTemplates_5 : integer = 5 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwWidgetTemplates_name_length : integer = 100 [used].
    field_wwWidgetTemplates_data_length : integer = 0 [used].

% WWIMAGES
    systable_wwImages : string = "wwimages" [used].
    field_wwImages_id  : integer  = 1 [used].                      /* integer  identity("wwImages") */
    field_wwImages_name  : integer  = 2 [used].                    /* string 255  mandatory */
    field_wwImages_prefix  : integer  = 3 [used].                  /* string 1024  mandatory  ? */
    field_wwImages_mime  : integer  = 4 [used].                    /* string 50  mandatory */
    field_wwImages_image  : integer  = 5 [used].                   /* binary     */
    name_wwImages_id ="id" [used].
    name_wwImages_name ="name" [used].
    name_wwImages_prefix ="prefix" [used].
    name_wwImages_mime ="mime" [used].
    name_wwImages_image ="image" [used].
    z_checksum_wwImages__bQSPl4KudW4qZ1CZ4dtmpg__5 : integer = 5 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwImages_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwImages_5 : integer = 5 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwImages_name_length : integer = 255 [used].
    field_wwImages_prefix_length : integer = 1024 [used].
    field_wwImages_mime_length : integer = 50 [used].

% WWAPPSETTINGS
    systable_wwAppSettings : string = "wwappsettings" [used].
    field_wwAppSettings_name  : integer  = 1 [used].               /* string 100  mandatory */
    field_wwAppSettings_JSONValue  : integer  = 2 [used].          /* string 0  mandatory */
    field_wwAppSettings_EnvVarName  : integer  = 3 [used].         /* string 255 */
    name_wwAppSettings_name ="name" [used].
    name_wwAppSettings_JSONValue ="jsonvalue" [used].
    name_wwAppSettings_EnvVarName ="envvarname" [used].
    z_checksum_wwAppSettings__ryTMWpnUD76wf80n7TIQ__3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwAppSettings_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwAppSettings_3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwAppSettings_name_length : integer = 100 [used].
    field_wwAppSettings_JSONValue_length : integer = 0 [used].
    field_wwAppSettings_EnvVarName_length : integer = 255 [used].

% WWAPPPERMISSIONS
    systable_wwAppPermissions : string = "wwapppermissions" [used].
    field_wwAppPermissions_groupOrUserID  : integer  = 1 [used].   /* integer    */
    field_wwAppPermissions_permissionId  : integer  = 2 [used].    /* integer    */
    name_wwAppPermissions_groupOrUserID ="grouporuserid" [used].
    name_wwAppPermissions_permissionId ="permissionid" [used].
    z_checksum_wwAppPermissions__23qIab6fSnNxKGtJCuauew__2 : integer = 2 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwAppPermissions_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwAppPermissions_2 : integer = 2 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

% WWDATAPERMISSIONS
    systable_wwDataPermissions : string = "wwdatapermissions" [used].
    field_wwDataPermissions_dataPermissionID  : integer  = 1 [used]. /* integer  default:  foreign key to wwDataPermissionsDef.id*/
    field_wwDataPermissions_aql  : integer  = 2 [used].            /* string 0   */
    field_wwDataPermissions_userID  : integer  = 3 [used].         /* integer    */
    name_wwDataPermissions_dataPermissionID ="datapermissionid" [used].
    name_wwDataPermissions_aql ="aql" [used].
    name_wwDataPermissions_userID ="userid" [used].
    z_checksum_wwDataPermissions__peoKixNjocbcVayYseEw__3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwDataPermissions_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwDataPermissions_3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwDataPermissions_aql_length : integer = 0 [used].

% WWDATAPERMISSIONSDEF
    systable_wwDataPermissionsDef : string = "wwdatapermissionsdef" [used].
    field_wwDataPermissionsDef_id  : integer  = 1 [used].          /* integer  identity("wwDataPermissionsDef") */
    field_wwDataPermissionsDef_dataSourceId  : integer  = 2 [used]. /* integer    */
    field_wwDataPermissionsDef_entity  : integer  = 3 [used].      /* string 100  mandatory */
    field_wwDataPermissionsDef_title  : integer  = 4 [used].       /* string 100 */
    field_wwDataPermissionsDef_dataPermissions  : integer  = 5 [used]. /* integer    */
    field_wwDataPermissionsDef_dataFilter  : integer  = 6 [used].  /* string 0   */
    field_wwDataPermissionsDef_groupID  : integer  = 7 [used].     /* integer    */
    name_wwDataPermissionsDef_id ="id" [used].
    name_wwDataPermissionsDef_dataSourceId ="datasourceid" [used].
    name_wwDataPermissionsDef_entity ="entity" [used].
    name_wwDataPermissionsDef_title ="title" [used].
    name_wwDataPermissionsDef_dataPermissions ="datapermissions" [used].
    name_wwDataPermissionsDef_dataFilter ="datafilter" [used].
    name_wwDataPermissionsDef_groupID ="groupid" [used].
    z_checksum_wwDataPermissionsDef__m5I65IPFz4KRFCZh3E3EQ__7 : integer = 7 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwDataPermissionsDef_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwDataPermissionsDef_7 : integer = 7 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwDataPermissionsDef_entity_length : integer = 100 [used].
    field_wwDataPermissionsDef_title_length : integer = 100 [used].
    field_wwDataPermissionsDef_dataFilter_length : integer = 0 [used].

% WWNEWDEVICES
    systable_wwNewDevices : string = "wwnewdevices" [used].
    field_wwNewDevices_Id  : integer  = 1 [used].                  /* integer  identity("wwNewDevices") */
    field_wwNewDevices_UserID  : integer  = 2 [used].              /* integer    */
    field_wwNewDevices_Fingerprint  : integer  = 3 [used].         /* string 0  mandatory */
    field_wwNewDevices_Time  : integer  = 4 [used].                /* core::localTimeValue */
    field_wwNewDevices_Token  : integer  = 5 [used].               /* string 0   */
    field_wwNewDevices_DeviceName  : integer  = 6 [used].          /* string 0  mandatory */
    field_wwNewDevices_Approved  : integer  = 7 [used].            /* integer    */
    name_wwNewDevices_Id ="id" [used].
    name_wwNewDevices_UserID ="userid" [used].
    name_wwNewDevices_Fingerprint ="fingerprint" [used].
    name_wwNewDevices_Time ="time" [used].
    name_wwNewDevices_Token ="token" [used].
    name_wwNewDevices_DeviceName ="devicename" [used].
    name_wwNewDevices_Approved ="approved" [used].
    z_checksum_wwNewDevices__BDMzdPU8iooPs5mRg63YBA__7 : integer = 7 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwNewDevices_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwNewDevices_7 : integer = 7 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwNewDevices_Fingerprint_length : integer = 0 [used].
    field_wwNewDevices_Token_length : integer = 0 [used].
    field_wwNewDevices_DeviceName_length : integer = 0 [used].

% WWDATASOURCES
    systable_wwDataSources : string = "wwdatasources" [used].
    field_wwDataSources_Id  : integer  = 1 [used].                 /* integer  identity("wwDataSources") */
    field_wwDataSources_Name  : integer  = 2 [used].               /* string 100  mandatory */
    field_wwDataSources_ConnectionString  : integer  = 3 [used].   /* string 0  mandatory */
    field_wwDataSources_TimeZone  : integer  = 4 [used].           /* string 0  mandatory */
    field_wwDataSources_analyzeOnStartup  : integer  = 5 [used].   /* integer    */
    field_wwDataSources_serverType  : integer  = 6 [used].         /* integer    */
    name_wwDataSources_Id ="id" [used].
    name_wwDataSources_Name ="name" [used].
    name_wwDataSources_ConnectionString ="connectionstring" [used].
    name_wwDataSources_TimeZone ="timezone" [used].
    name_wwDataSources_analyzeOnStartup ="analyzeonstartup" [used].
    name_wwDataSources_serverType ="servertype" [used].
    z_checksum_wwDataSources__HNZJrzkzYX8jMNKXitDSPw__6 : integer = 6 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwDataSources_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwDataSources_6 : integer = 6 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwDataSources_Name_length : integer = 100 [used].
    field_wwDataSources_ConnectionString_length : integer = 0 [used].
    field_wwDataSources_TimeZone_length : integer = 0 [used].

% WWRESOURCE
    systable_wwResource : string = "wwresource" [used].
    field_wwResource_guid  : integer  = 1 [used].                  /* string 40  mandatory */
    field_wwResource_dirId  : integer  = 2 [used].                 /* integer  default:  foreign key to wwDirTree.dirid*/
    field_wwResource_Name  : integer  = 3 [used].                  /* string 255  mandatory */
    field_wwResource_dateUpdated  : integer  = 4 [used].           /* core::localTimeValue */
    field_wwResource_MimeType  : integer  = 5 [used].              /* string 100 */
    field_wwResource_Data  : integer  = 6 [used].                  /* binary     */
    field_wwResource_Thumbnail  : integer  = 7 [used].             /* binary     */
    name_wwResource_guid ="guid" [used].
    name_wwResource_dirId ="dirid" [used].
    name_wwResource_Name ="name" [used].
    name_wwResource_dateUpdated ="dateupdated" [used].
    name_wwResource_MimeType ="mimetype" [used].
    name_wwResource_Data ="data" [used].
    name_wwResource_Thumbnail ="thumbnail" [used].
    z_checksum_wwResource__oT3FmUfeJ6mRw4FVQGCoQ__7 : integer = 7 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwResource_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwResource_7 : integer = 7 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwResource_guid_length : integer = 40 [used].
    field_wwResource_Name_length : integer = 255 [used].
    field_wwResource_MimeType_length : integer = 100 [used].

% WWENTITYMODELDIAGRAM
    systable_wwEntityModelDiagram : string = "wwentitymodeldiagram" [used].
    field_wwEntityModelDiagram_dataSourceId  : integer  = 1 [used]. /* integer  default:  foreign key to wwDataSources.id*/
    field_wwEntityModelDiagram_name  : integer  = 2 [used].        /* string 1024  mandatory */
    field_wwEntityModelDiagram_layoutData  : integer  = 3 [used].  /* string 0  mandatory */
    name_wwEntityModelDiagram_dataSourceId ="datasourceid" [used].
    name_wwEntityModelDiagram_name ="name" [used].
    name_wwEntityModelDiagram_layoutData ="layoutdata" [used].
    z_checksum_wwEntityModelDiagram__t0xfz6Nfah9lFLDSmdeYWg__3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwEntityModelDiagram_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwEntityModelDiagram_3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwEntityModelDiagram_name_length : integer = 1024 [used].
    field_wwEntityModelDiagram_layoutData_length : integer = 0 [used].

% WWWSUSAGE
    systable_wwWSUsage : string = "wwwsusage" [used].
    field_wwWSUsage_UserID  : integer  = 1 [used].                 /* integer    */
    field_wwWSUsage_WSID  : integer  = 2 [used].                   /* integer    */
    field_wwWSUsage_Time  : integer  = 3 [used].                   /* core::localTimeValue */
    name_wwWSUsage_UserID ="userid" [used].
    name_wwWSUsage_WSID ="wsid" [used].
    name_wwWSUsage_Time ="time" [used].
    z_checksum_wwWSUsage__sNzW1aPz8lEZvSbbm7U0KQ__3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwWSUsage_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwWSUsage_3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

% WWSQLTESTS
    systable_wwSQLTests : string = "wwsqltests" [used].
    field_wwSQLTests_Id  : integer  = 1 [used].                    /* integer  identity("wwSQLTests") */
    field_wwSQLTests_dataSourceId  : integer  = 2 [used].          /* integer    */
    field_wwSQLTests_AQL  : integer  = 3 [used].                   /* string 0  mandatory */
    field_wwSQLTests_SQL  : integer  = 4 [used].                   /* string 0  mandatory */
    name_wwSQLTests_Id ="id" [used].
    name_wwSQLTests_dataSourceId ="datasourceid" [used].
    name_wwSQLTests_AQL ="aql" [used].
    name_wwSQLTests_SQL ="sql" [used].
    z_checksum_wwSQLTests__fkbG9LMOzsEersQJukC12g__4 : integer = 4 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwSQLTests_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwSQLTests_4 : integer = 4 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwSQLTests_AQL_length : integer = 0 [used].
    field_wwSQLTests_SQL_length : integer = 0 [used].

% WWSQLTESTSPARMVALUES
    systable_wwSQLTestsParmValues : string = "wwsqltestsparmvalues" [used].
    field_wwSQLTestsParmValues_Id  : integer  = 1 [used].          /* integer  identity("wwSQLTestsParmValues") */
    field_wwSQLTestsParmValues_QueryID  : integer  = 2 [used].     /* integer  default:  foreign key to wwSQLTests.Id*/
    field_wwSQLTestsParmValues_ParamValueList  : integer  = 3 [used]. /* string 0  mandatory */
    name_wwSQLTestsParmValues_Id ="id" [used].
    name_wwSQLTestsParmValues_QueryID ="queryid" [used].
    name_wwSQLTestsParmValues_ParamValueList ="paramvaluelist" [used].
    z_checksum_wwSQLTestsParmValues__GUqtq4jJec0C2j4Nmm5VnQ__3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwSQLTestsParmValues_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwSQLTestsParmValues_3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwSQLTestsParmValues_ParamValueList_length : integer = 0 [used].

% WWSTATAQL
    systable_wwStatAQL : string = "wwstataql" [used].
    field_wwStatAQL_Id  : integer  = 1 [used].                     /* integer  identity("wwStatAQL") */
    field_wwStatAQL_AQL  : integer  = 2 [used].                    /* string 0  mandatory */
    field_wwStatAQL_Hash  : integer  = 3 [used].                   /* string 30  mandatory */
    name_wwStatAQL_Id ="id" [used].
    name_wwStatAQL_AQL ="aql" [used].
    name_wwStatAQL_Hash ="hash" [used].
    z_checksum_wwStatAQL__cfGL053ISwcULWOaPa9o8Q__3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwStatAQL_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwStatAQL_3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwStatAQL_AQL_length : integer = 0 [used].
    field_wwStatAQL_Hash_length : integer = 30 [used].

% WWSTATSQL
    systable_wwStatSQL : string = "wwstatsql" [used].
    field_wwStatSQL_Id  : integer  = 1 [used].                     /* integer  identity("wwStatSQL") */
    field_wwStatSQL_SQL  : integer  = 2 [used].                    /* string 0  mandatory */
    field_wwStatSQL_Hash  : integer  = 3 [used].                   /* string 30  mandatory */
    name_wwStatSQL_Id ="id" [used].
    name_wwStatSQL_SQL ="sql" [used].
    name_wwStatSQL_Hash ="hash" [used].
    z_checksum_wwStatSQL__s4RNxyaQr8PTUlJdCEnYg__3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwStatSQL_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwStatSQL_3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwStatSQL_SQL_length : integer = 0 [used].
    field_wwStatSQL_Hash_length : integer = 30 [used].

% WWSTATPARAMS
    systable_wwStatParams : string = "wwstatparams" [used].
    field_wwStatParams_Id  : integer  = 1 [used].                  /* integer  identity("wwStatParams") */
    field_wwStatParams_Params  : integer  = 2 [used].              /* string 0  mandatory */
    field_wwStatParams_Hash  : integer  = 3 [used].                /* string 30  mandatory */
    name_wwStatParams_Id ="id" [used].
    name_wwStatParams_Params ="params" [used].
    name_wwStatParams_Hash ="hash" [used].
    z_checksum_wwStatParams__nNrP5jMOcuoAsuL4AFnw__3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwStatParams_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwStatParams_3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwStatParams_Params_length : integer = 0 [used].
    field_wwStatParams_Hash_length : integer = 30 [used].

% WWSTATISTICS
    systable_wwStatistics : string = "wwstatistics" [used].
    field_wwStatistics_ID  : integer  = 1 [used].                  /* integer  identity("wwStatistics") */
    field_wwStatistics_AQLID  : integer  = 2 [used].               /* integer  default:  foreign key to wwStatAQL.Id*/
    field_wwStatistics_SQLID  : integer  = 3 [used].               /* integer  default:  foreign key to wwStatSQL.Id*/
    field_wwStatistics_ParamID  : integer  = 4 [used].             /* integer  default:  foreign key to wwStatParams.Id*/
    field_wwStatistics_DataSourceID  : integer  = 5 [used].        /* integer    */
    field_wwStatistics_UserID  : integer  = 6 [used].              /* integer  default:  foreign key to wwUsers.userId*/
    field_wwStatistics_WSID  : integer  = 7 [used].                /* integer    */
    field_wwStatistics_WidgetID  : integer  = 8 [used].            /* integer    */
    field_wwStatistics_startCall  : integer  = 9 [used].           /* core::localTimeValue */
    field_wwStatistics_queryTime  : integer  = 10 [used].          /* integer    */
    field_wwStatistics_succeeded  : integer  = 11 [used].          /* integer    */
    name_wwStatistics_ID ="id" [used].
    name_wwStatistics_AQLID ="aqlid" [used].
    name_wwStatistics_SQLID ="sqlid" [used].
    name_wwStatistics_ParamID ="paramid" [used].
    name_wwStatistics_DataSourceID ="datasourceid" [used].
    name_wwStatistics_UserID ="userid" [used].
    name_wwStatistics_WSID ="wsid" [used].
    name_wwStatistics_WidgetID ="widgetid" [used].
    name_wwStatistics_startCall ="startcall" [used].
    name_wwStatistics_queryTime ="querytime" [used].
    name_wwStatistics_succeeded ="succeeded" [used].
    z_checksum_wwStatistics__nWQKH4LDBUfiFgQaRnUSA__11 : integer = 11 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwStatistics_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwStatistics_11 : integer = 11 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

% WWSTATERRORS
    systable_wwStatErrors : string = "wwstaterrors" [used].
    field_wwStatErrors_Id  : integer  = 1 [used].                  /* integer  identity("wwStatErrors") */
    field_wwStatErrors_QueryID  : integer  = 2 [used].             /* integer    */
    field_wwStatErrors_Error  : integer  = 3 [used].               /* string 1024  mandatory */
    name_wwStatErrors_Id ="id" [used].
    name_wwStatErrors_QueryID ="queryid" [used].
    name_wwStatErrors_Error ="error" [used].
    z_checksum_wwStatErrors__x0kvD3Dkd9liEIbqB6eFow__3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwStatErrors_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwStatErrors_3 : integer = 3 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwStatErrors_Error_length : integer = 1024 [used].

% WWEXPORT
    systable_wwExport : string = "wwexport" [used].
    field_wwExport_Id  : integer  = 1 [used].                      /* integer  identity("wwExport") */
    field_wwExport_Name  : integer  = 2 [used].                    /* string 1024  mandatory */
    field_wwExport_ExportContent  : integer  = 3 [used].           /* string 0  mandatory */
    field_wwExport_whenUpdated  : integer  = 4 [used].             /* core::localTimeValue */
    name_wwExport_Id ="id" [used].
    name_wwExport_Name ="name" [used].
    name_wwExport_ExportContent ="exportcontent" [used].
    name_wwExport_whenUpdated ="whenupdated" [used].
    z_checksum_wwExport__iHLH3J5RniwT7yBGunYBQ__4 : integer = 4 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwExport_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwExport_4 : integer = 4 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwExport_Name_length : integer = 1024 [used].
    field_wwExport_ExportContent_length : integer = 0 [used].

% WWSESSIONSTORE
    systable_wwSessionStore : string = "wwsessionstore" [used].
    field_wwSessionStore_SessionId  : integer  = 1 [used].         /* integer  identity("wwSessionStore") */
    field_wwSessionStore_userId  : integer  = 2 [used].            /* integer  default:  foreign key to wwUsers.userId*/
    field_wwSessionStore_authSourceType  : integer  = 3 [used].    /* integer    */
    field_wwSessionStore_authSourceId  : integer  = 4 [used].      /* string 255 */
    field_wwSessionStore_samlSessionIndex  : integer  = 5 [used].  /* string 50  */
    field_wwSessionStore_samlSubject  : integer  = 6 [used].       /* string 255 */
    field_wwSessionStore_oidTokens  : integer  = 7 [used].         /* string 4000 */
    field_wwSessionStore_refreshToken  : integer  = 8 [used].      /* string 64  mandatory */
    field_wwSessionStore_prevRefreshToken  : integer  = 9 [used].  /* string 64  */
    field_wwSessionStore_issuedAt  : integer  = 10 [used].         /* core::localTimeValue */
    field_wwSessionStore_lastUsedAt  : integer  = 11 [used].       /* core::localTimeValue */
    field_wwSessionStore_expiresAt  : integer  = 12 [used].        /* core::localTimeValue */
    field_wwSessionStore_idleExpiresAt  : integer  = 13 [used].    /* core::localTimeValue */
    field_wwSessionStore_prevExpiresAt  : integer  = 14 [used].    /* core::localTimeValue */
    name_wwSessionStore_SessionId ="sessionid" [used].
    name_wwSessionStore_userId ="userid" [used].
    name_wwSessionStore_authSourceType ="authsourcetype" [used].
    name_wwSessionStore_authSourceId ="authsourceid" [used].
    name_wwSessionStore_samlSessionIndex ="samlsessionindex" [used].
    name_wwSessionStore_samlSubject ="samlsubject" [used].
    name_wwSessionStore_oidTokens ="oidtokens" [used].
    name_wwSessionStore_refreshToken ="refreshtoken" [used].
    name_wwSessionStore_prevRefreshToken ="prevrefreshtoken" [used].
    name_wwSessionStore_issuedAt ="issuedat" [used].
    name_wwSessionStore_lastUsedAt ="lastusedat" [used].
    name_wwSessionStore_expiresAt ="expiresat" [used].
    name_wwSessionStore_idleExpiresAt ="idleexpiresat" [used].
    name_wwSessionStore_prevExpiresAt ="prevexpiresat" [used].
    z_checksum_wwSessionStore__4DQXJIqx3RkDu7dSYq1Q__14 : integer = 14 [used]. /* to enable the compiler to make compiletime evaluation datastructure (field, valuetype,length)* */
    z_reference_checksum_wwSessionStore_11FxOYiYfpMxmANj4kGJzg_0 : integer = 0 [used]. /* [] */

    z_no_of_fields_wwSessionStore_14 : integer = 14 [used]. /* to enable the compiler to make compiletime evaluation of the fieldcount */

    field_wwSessionStore_authSourceId_length : integer = 255 [used].
    field_wwSessionStore_samlSessionIndex_length : integer = 50 [used].
    field_wwSessionStore_samlSubject_length : integer = 255 [used].
    field_wwSessionStore_oidTokens_length : integer = 4000 [used].
    field_wwSessionStore_refreshToken_length : integer = 64 [used].
    field_wwSessionStore_prevRefreshToken_length : integer = 64 [used].

end class  ww_dataModelConstants
