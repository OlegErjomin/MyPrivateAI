/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

class activeds_types

domains
    comAds_caseignore_list = comAds_caseignore_list(comAds_caseignore_list Next, string String).

domains
    structads_caseignore_list = structads_caseignore_list(structads_caseignore_list Next, string String).

domains
    comAds_octet_list = comAds_octet_list(comAds_octet_list Next, unsigned Length, pointer Data).

domains
    structads_octet_list = structads_octet_list(structads_octet_list Next, unsigned Length, pointer Data).

domains
    comLarge_integer = comLarge_integer(integer64 QuadPart).

domains
    structlarge_integer = structlarge_integer(integer64 QuadPart).

domains
    comSystemtime =
        comSystemtime(
            core::unsigned16 WYear,
            core::unsigned16 WMonth,
            core::unsigned16 WDayOfWeek,
            core::unsigned16 WDay,
            core::unsigned16 WHour,
            core::unsigned16 WMinute,
            core::unsigned16 WSecond,
            core::unsigned16 WMilliseconds).

domains
    structsystemtime =
        structsystemtime(
            core::unsigned16 WYear,
            core::unsigned16 WMonth,
            core::unsigned16 WDayOfWeek,
            core::unsigned16 WDay,
            core::unsigned16 WHour,
            core::unsigned16 WMinute,
            core::unsigned16 WSecond,
            core::unsigned16 WMilliseconds).

domains
    comMidl___midl_itf_ads_0000_0000_0002 = comMidl___midl_itf_ads_0000_0000_0002(unsigned DwLength, pointer LpValue).

domains
    structmidl___midl_itf_ads_0000_0000_0002 = structmidl___midl_itf_ads_0000_0000_0002(unsigned DwLength, pointer LpValue).

domains
    comMidl___midl_itf_ads_0000_0000_0003 = comMidl___midl_itf_ads_0000_0000_0003(unsigned DwLength, pointer LpValue).

domains
    structmidl___midl_itf_ads_0000_0000_0003 = structmidl___midl_itf_ads_0000_0000_0003(unsigned DwLength, pointer LpValue).

domains
    comMidl___midl_itf_ads_0000_0000_0004 = comMidl___midl_itf_ads_0000_0000_0004(unsigned DwLength, pointer LpValue).

domains
    structmidl___midl_itf_ads_0000_0000_0004 = structmidl___midl_itf_ads_0000_0000_0004(unsigned DwLength, pointer LpValue).

domains
    comMidl___midl_itf_ads_0000_0000_0005 = comMidl___midl_itf_ads_0000_0000_0005(unsigned Type, string VolumeName, string Path).

domains
    structmidl___midl_itf_ads_0000_0000_0005 = structmidl___midl_itf_ads_0000_0000_0005(unsigned Type, string VolumeName, string Path).

domains
    comMidl___midl_itf_ads_0000_0000_0006 = comMidl___midl_itf_ads_0000_0000_0006(string PostalAddress).

domains
    structmidl___midl_itf_ads_0000_0000_0006 = structmidl___midl_itf_ads_0000_0000_0006(string PostalAddress).

domains
    comMidl___midl_itf_ads_0000_0000_0007 = comMidl___midl_itf_ads_0000_0000_0007(unsigned WholeSeconds, unsigned EventID).

domains
    structmidl___midl_itf_ads_0000_0000_0007 = structmidl___midl_itf_ads_0000_0000_0007(unsigned WholeSeconds, unsigned EventID).

domains
    comMidl___midl_itf_ads_0000_0000_0008 = comMidl___midl_itf_ads_0000_0000_0008(unsigned RemoteID, string ObjectName).

domains
    structmidl___midl_itf_ads_0000_0000_0008 = structmidl___midl_itf_ads_0000_0000_0008(unsigned RemoteID, string ObjectName).

domains
    comMidl___midl_itf_ads_0000_0000_0009 = comMidl___midl_itf_ads_0000_0000_0009(string ObjectName, unsigned Level, unsigned Interval).

domains
    structmidl___midl_itf_ads_0000_0000_0009 = structmidl___midl_itf_ads_0000_0000_0009(string ObjectName, unsigned Level, unsigned Interval).

domains
    comMidl___midl_itf_ads_0000_0000_0010 = comMidl___midl_itf_ads_0000_0000_0010(string ObjectName, unsigned Amount).

domains
    structmidl___midl_itf_ads_0000_0000_0010 = structmidl___midl_itf_ads_0000_0000_0010(string ObjectName, unsigned Amount).

domains
    comMidl___midl_itf_ads_0000_0000_0011 = comMidl___midl_itf_ads_0000_0000_0011(unsigned AddressType, unsigned AddressLength, pointer Address).

domains
    structmidl___midl_itf_ads_0000_0000_0011 =
        structmidl___midl_itf_ads_0000_0000_0011(unsigned AddressType, unsigned AddressLength, pointer Address).

domains
    comMidl___midl_itf_ads_0000_0000_0012 =
        comMidl___midl_itf_ads_0000_0000_0012(
            string ServerName,
            unsigned ReplicaType,
            unsigned ReplicaNumber,
            unsigned Count,
            comMidl___midl_itf_ads_0000_0000_0011 ReplicaAddressHints).

domains
    structmidl___midl_itf_ads_0000_0000_0012 =
        structmidl___midl_itf_ads_0000_0000_0012(
            string ServerName,
            unsigned ReplicaType,
            unsigned ReplicaNumber,
            unsigned Count,
            structmidl___midl_itf_ads_0000_0000_0011 ReplicaAddressHints).

domains
    comMidl___midl_itf_ads_0000_0000_0013 = comMidl___midl_itf_ads_0000_0000_0013(string TelephoneNumber, unsigned NumberOfBits, pointer Parameters).

domains
    structmidl___midl_itf_ads_0000_0000_0013 =
        structmidl___midl_itf_ads_0000_0000_0013(string TelephoneNumber, unsigned NumberOfBits, pointer Parameters).

domains
    comMidl___midl_itf_ads_0000_0000_0014 = comMidl___midl_itf_ads_0000_0000_0014(string Address, unsigned Type).

domains
    structmidl___midl_itf_ads_0000_0000_0014 = structmidl___midl_itf_ads_0000_0000_0014(string Address, unsigned Type).

domains
    comMidl___midl_itf_ads_0000_0000_0015 = comMidl___midl_itf_ads_0000_0000_0015(unsigned DwLength, pointer LpBinaryValue, string PszDNString).

domains
    structmidl___midl_itf_ads_0000_0000_0015 = structmidl___midl_itf_ads_0000_0000_0015(unsigned DwLength, pointer LpBinaryValue, string PszDNString).

domains
    comMidl___midl_itf_ads_0000_0000_0016 = comMidl___midl_itf_ads_0000_0000_0016(string PszStringValue, string PszDNString).

domains
    structmidl___midl_itf_ads_0000_0000_0016 = structmidl___midl_itf_ads_0000_0000_0016(string PszStringValue, string PszDNString).

domains
    comMidl___midl_itf_ads_0000_0000_0017 =
        comMidl___midl_itf_ads_0000_0000_0017(
            string DNString,
            string CaseExactString,
            string CaseIgnoreString,
            string PrintableString,
            string NumericString,
            unsigned Boolean,
            unsigned Integer,
            comMidl___midl_itf_ads_0000_0000_0002 OctetString [inline],
            comSystemtime UTCTime [inline],
            comLarge_integer LargeInteger [inline],
            string ClassName,
            comMidl___midl_itf_ads_0000_0000_0004 ProviderSpecific [inline],
            comAds_caseignore_list PCaseIgnoreList,
            comAds_octet_list POctetList,
            comMidl___midl_itf_ads_0000_0000_0005 PPath,
            comMidl___midl_itf_ads_0000_0000_0006 PPostalAddress,
            comMidl___midl_itf_ads_0000_0000_0007 Timestamp [inline],
            comMidl___midl_itf_ads_0000_0000_0008 BackLink [inline],
            comMidl___midl_itf_ads_0000_0000_0009 PTypedName,
            comMidl___midl_itf_ads_0000_0000_0010 Hold [inline],
            comMidl___midl_itf_ads_0000_0000_0011 PNetAddress,
            comMidl___midl_itf_ads_0000_0000_0012 PReplicaPointer,
            comMidl___midl_itf_ads_0000_0000_0013 PFaxNumber,
            comMidl___midl_itf_ads_0000_0000_0014 Email [inline],
            comMidl___midl_itf_ads_0000_0000_0003 SecurityDescriptor [inline],
            comMidl___midl_itf_ads_0000_0000_0015 PDNWithBinary,
            comMidl___midl_itf_ads_0000_0000_0016 PDNWithString).

domains
    structmidl___midl_itf_ads_0000_0000_0017 =
        structmidl___midl_itf_ads_0000_0000_0017(
            string DNString,
            string CaseExactString,
            string CaseIgnoreString,
            string PrintableString,
            string NumericString,
            unsigned Boolean,
            unsigned Integer,
            structmidl___midl_itf_ads_0000_0000_0002 OctetString,
            structsystemtime UTCTime,
            structlarge_integer LargeInteger,
            string ClassName,
            structmidl___midl_itf_ads_0000_0000_0004 ProviderSpecific,
            structads_caseignore_list PCaseIgnoreList,
            structads_octet_list POctetList,
            structmidl___midl_itf_ads_0000_0000_0005 PPath,
            structmidl___midl_itf_ads_0000_0000_0006 PPostalAddress,
            structmidl___midl_itf_ads_0000_0000_0007 Timestamp,
            structmidl___midl_itf_ads_0000_0000_0008 BackLink,
            structmidl___midl_itf_ads_0000_0000_0009 PTypedName,
            structmidl___midl_itf_ads_0000_0000_0010 Hold,
            structmidl___midl_itf_ads_0000_0000_0011 PNetAddress,
            structmidl___midl_itf_ads_0000_0000_0012 PReplicaPointer,
            structmidl___midl_itf_ads_0000_0000_0013 PFaxNumber,
            structmidl___midl_itf_ads_0000_0000_0014 Email,
            structmidl___midl_itf_ads_0000_0000_0003 SecurityDescriptor,
            structmidl___midl_itf_ads_0000_0000_0015 PDNWithBinary,
            structmidl___midl_itf_ads_0000_0000_0016 PDNWithString).

domains
    comAds_attr_def = comAds_attr_def(string PszAttrName, enum_adstypeenum DwADsType, unsigned DwMinRange, unsigned DwMaxRange, integer FMultiValued).

domains
    structads_attr_def =
        structads_attr_def(string PszAttrName, enum_adstypeenum DwADsType, unsigned DwMinRange, unsigned DwMaxRange, integer FMultiValued).

domains
    comAds_attr_info =
        comAds_attr_info(string PszAttrName, unsigned DwControlCode, enum_adstypeenum DwADsType, comAdsvalue PADsValues, unsigned DwNumValues).

domains
    structads_attr_info =
        structads_attr_info(string PszAttrName, unsigned DwControlCode, enum_adstypeenum DwADsType, structadsvalue PADsValues, unsigned DwNumValues).

domains
    comAds_class_def =
        comAds_class_def(
            string PszClassName,
            unsigned DwMandatoryAttrs,
            pString PpszMandatoryAttrs,
            unsigned OptionalAttrs,
            pPString PpszOptionalAttrs,
            unsigned DwNamingAttrs,
            pPString PpszNamingAttrs,
            unsigned DwSuperClasses,
            pPString PpszSuperClasses,
            integer FIsContainer).

domains
    structads_class_def =
        structads_class_def(
            string PszClassName,
            unsigned DwMandatoryAttrs,
            pString PpszMandatoryAttrs,
            unsigned OptionalAttrs,
            pPString PpszOptionalAttrs,
            unsigned DwNamingAttrs,
            pPString PpszNamingAttrs,
            unsigned DwSuperClasses,
            pPString PpszSuperClasses,
            integer FIsContainer).

domains
    comAds_object_info = comAds_object_info(string PszRDN, string PszObjectDN, string PszParentDN, string PszSchemaDN, string PszClassName).

domains
    structads_object_info = structads_object_info(string PszRDN, string PszObjectDN, string PszParentDN, string PszSchemaDN, string PszClassName).

domains
    comAdsvalue = comAdsvalue(enum_adstypeenum DwType, comMidl___midl_itf_ads_0000_0000_0017 MIDL____MIDL_itf_ads_0000_00000000 [inline]).

domains
    structadsvalue = structadsvalue(enum_adstypeenum DwType, structmidl___midl_itf_ads_0000_0000_0017 MIDL____MIDL_itf_ads_0000_00000000).

domains
    comAds_search_column =
        comAds_search_column(string PszAttrName, enum_adstypeenum DwADsType, comAdsvalue PADsValues, unsigned DwNumValues, pointer HReserved).

domains
    ads_search_column =
        ads_search_column(string PszAttrName, enum_adstypeenum DwADsType, structadsvalue PADsValues, unsigned DwNumValues, pointer HReserved).

domains
    comAds_searchpref_info = comAds_searchpref_info(enum_ads_searchpref_enum DwSearchPref, comAdsvalue VValue [inline], enum_ads_statusenum DwStatus).

domains
    ads_searchpref_info = ads_searchpref_info(enum_ads_searchpref_enum DwSearchPref, structadsvalue VValue, enum_ads_statusenum DwStatus).

constants
    ads_searchpref_asynchronous : enum_ads_searchpref_enum = 0.
    ads_searchpref_deref_aliases : enum_ads_searchpref_enum = 1.
    ads_searchpref_size_limit : enum_ads_searchpref_enum = 2.
    ads_searchpref_time_limit : enum_ads_searchpref_enum = 3.
    ads_searchpref_attribtypes_only : enum_ads_searchpref_enum = 4.
    ads_searchpref_search_scope : enum_ads_searchpref_enum = 5.
    ads_searchpref_timeout : enum_ads_searchpref_enum = 6.
    ads_searchpref_pagesize : enum_ads_searchpref_enum = 7.
    ads_searchpref_paged_time_limit : enum_ads_searchpref_enum = 8.
    ads_searchpref_chase_referrals : enum_ads_searchpref_enum = 9.
    ads_searchpref_sort_on : enum_ads_searchpref_enum = 10.
    ads_searchpref_cache_results : enum_ads_searchpref_enum = 11.
    ads_searchpref_dirsync : enum_ads_searchpref_enum = 12.
    ads_searchpref_tombstone : enum_ads_searchpref_enum = 13.
    ads_searchpref_vlv : enum_ads_searchpref_enum = 14.
    ads_searchpref_attribute_query : enum_ads_searchpref_enum = 15.
    ads_searchpref_security_mask : enum_ads_searchpref_enum = 16.
    ads_searchpref_dirsync_flag : enum_ads_searchpref_enum = 17.
    ads_searchpref_extended_dn : enum_ads_searchpref_enum = 18.

domains
    enum_ads_searchpref_enum = unsigned.

constants
    ads_status_s_ok : enum_ads_statusenum = 0.
    ads_status_invalid_searchpref : enum_ads_statusenum = 1.
    ads_status_invalid_searchprefvalue : enum_ads_statusenum = 2.

domains
    enum_ads_statusenum = unsigned.

constants
    adstype_invalid : enum_adstypeenum = 0.
    adstype_dn_string : enum_adstypeenum = 1.
    adstype_case_exact_string : enum_adstypeenum = 2.
    adstype_case_ignore_string : enum_adstypeenum = 3.
    adstype_printable_string : enum_adstypeenum = 4.
    adstype_numeric_string : enum_adstypeenum = 5.
    adstype_boolean : enum_adstypeenum = 6.
    adstype_integer : enum_adstypeenum = 7.
    adstype_octet_string : enum_adstypeenum = 8.
    adstype_utc_time : enum_adstypeenum = 9.
    adstype_large_integer : enum_adstypeenum = 10.
    adstype_prov_specific : enum_adstypeenum = 11.
    adstype_object_class : enum_adstypeenum = 12.
    adstype_caseignore_list : enum_adstypeenum = 13.
    adstype_octet_list : enum_adstypeenum = 14.
    adstype_path : enum_adstypeenum = 15.
    adstype_postaladdress : enum_adstypeenum = 16.
    adstype_timestamp : enum_adstypeenum = 17.
    adstype_backlink : enum_adstypeenum = 18.
    adstype_typedname : enum_adstypeenum = 19.
    adstype_hold : enum_adstypeenum = 20.
    adstype_netaddress : enum_adstypeenum = 21.
    adstype_replicapointer : enum_adstypeenum = 22.
    adstype_faxnumber : enum_adstypeenum = 23.
    adstype_email : enum_adstypeenum = 24.
    adstype_nt_security_descriptor : enum_adstypeenum = 25.
    adstype_unknown : enum_adstypeenum = 26.
    adstype_dn_with_binary : enum_adstypeenum = 27.
    adstype_dn_with_string : enum_adstypeenum = 28.

domains
    enum_adstypeenum = unsigned.

domains
    pComAds_attr_def = pComAds_attr_def(comAds_attr_def Value).

domains
    pComAds_class_def = pComAds_class_def(comAds_class_def Value).

domains
    pPString = pPString(pString Value).

domains
    pString = pString(string Value).

domains
    pStructads_attr_def = pStructads_attr_def(structads_attr_def Value).

domains
    pStructads_class_def = pStructads_class_def(structads_class_def Value).

predicates
    comToProlog_structads_caseignore_list : (comAds_caseignore_list Com, comMemory::memoryFlag Release) -> structads_caseignore_list Prolog.
    comToProlog_structads_octet_list : (comAds_octet_list Com, comMemory::memoryFlag Release) -> structads_octet_list Prolog.
    comToProlog_structlarge_integer : (comLarge_integer Com, comMemory::memoryFlag Release) -> structlarge_integer Prolog.
    comToProlog_structsystemtime : (comSystemtime Com, comMemory::memoryFlag Release) -> structsystemtime Prolog.
    comToProlog_structmidl___midl_itf_ads_0000_0000_0002 : (comMidl___midl_itf_ads_0000_0000_0002 Com, comMemory::memoryFlag Release)
        -> structmidl___midl_itf_ads_0000_0000_0002 Prolog.
    comToProlog_structmidl___midl_itf_ads_0000_0000_0003 : (comMidl___midl_itf_ads_0000_0000_0003 Com, comMemory::memoryFlag Release)
        -> structmidl___midl_itf_ads_0000_0000_0003 Prolog.
    comToProlog_structmidl___midl_itf_ads_0000_0000_0004 : (comMidl___midl_itf_ads_0000_0000_0004 Com, comMemory::memoryFlag Release)
        -> structmidl___midl_itf_ads_0000_0000_0004 Prolog.
    comToProlog_structmidl___midl_itf_ads_0000_0000_0005 : (comMidl___midl_itf_ads_0000_0000_0005 Com, comMemory::memoryFlag Release)
        -> structmidl___midl_itf_ads_0000_0000_0005 Prolog.
    comToProlog_structmidl___midl_itf_ads_0000_0000_0006 : (comMidl___midl_itf_ads_0000_0000_0006 Com, comMemory::memoryFlag Release)
        -> structmidl___midl_itf_ads_0000_0000_0006 Prolog.
    comToProlog_structmidl___midl_itf_ads_0000_0000_0007 : (comMidl___midl_itf_ads_0000_0000_0007 Com, comMemory::memoryFlag Release)
        -> structmidl___midl_itf_ads_0000_0000_0007 Prolog.
    comToProlog_structmidl___midl_itf_ads_0000_0000_0008 : (comMidl___midl_itf_ads_0000_0000_0008 Com, comMemory::memoryFlag Release)
        -> structmidl___midl_itf_ads_0000_0000_0008 Prolog.
    comToProlog_structmidl___midl_itf_ads_0000_0000_0009 : (comMidl___midl_itf_ads_0000_0000_0009 Com, comMemory::memoryFlag Release)
        -> structmidl___midl_itf_ads_0000_0000_0009 Prolog.
    comToProlog_structmidl___midl_itf_ads_0000_0000_0010 : (comMidl___midl_itf_ads_0000_0000_0010 Com, comMemory::memoryFlag Release)
        -> structmidl___midl_itf_ads_0000_0000_0010 Prolog.
    comToProlog_structmidl___midl_itf_ads_0000_0000_0011 : (comMidl___midl_itf_ads_0000_0000_0011 Com, comMemory::memoryFlag Release)
        -> structmidl___midl_itf_ads_0000_0000_0011 Prolog.
    comToProlog_structmidl___midl_itf_ads_0000_0000_0012 : (comMidl___midl_itf_ads_0000_0000_0012 Com, comMemory::memoryFlag Release)
        -> structmidl___midl_itf_ads_0000_0000_0012 Prolog.
    comToProlog_structmidl___midl_itf_ads_0000_0000_0013 : (comMidl___midl_itf_ads_0000_0000_0013 Com, comMemory::memoryFlag Release)
        -> structmidl___midl_itf_ads_0000_0000_0013 Prolog.
    comToProlog_structmidl___midl_itf_ads_0000_0000_0014 : (comMidl___midl_itf_ads_0000_0000_0014 Com, comMemory::memoryFlag Release)
        -> structmidl___midl_itf_ads_0000_0000_0014 Prolog.
    comToProlog_structmidl___midl_itf_ads_0000_0000_0015 : (comMidl___midl_itf_ads_0000_0000_0015 Com, comMemory::memoryFlag Release)
        -> structmidl___midl_itf_ads_0000_0000_0015 Prolog.
    comToProlog_structmidl___midl_itf_ads_0000_0000_0016 : (comMidl___midl_itf_ads_0000_0000_0016 Com, comMemory::memoryFlag Release)
        -> structmidl___midl_itf_ads_0000_0000_0016 Prolog.
    comToProlog_structmidl___midl_itf_ads_0000_0000_0017 : (comMidl___midl_itf_ads_0000_0000_0017 Com, comMemory::memoryFlag Release)
        -> structmidl___midl_itf_ads_0000_0000_0017 Prolog.
    comToProlog_structads_attr_def : (comAds_attr_def Com, comMemory::memoryFlag Release) -> structads_attr_def Prolog.
    comToProlog_structads_attr_info : (comAds_attr_info Com, comMemory::memoryFlag Release) -> structads_attr_info Prolog.
    comToProlog_structads_class_def : (comAds_class_def Com, comMemory::memoryFlag Release) -> structads_class_def Prolog.
    comToProlog_structads_object_info : (comAds_object_info Com, comMemory::memoryFlag Release) -> structads_object_info Prolog.
    comToProlog_structadsvalue : (comAdsvalue Com, comMemory::memoryFlag Release) -> structadsvalue Prolog.
    comToProlog_ads_search_column : (comAds_search_column Com, comMemory::memoryFlag Release) -> ads_search_column Prolog.
    comToProlog_ads_searchpref_info : (comAds_searchpref_info Com, comMemory::memoryFlag Release) -> ads_searchpref_info Prolog.

predicates
    prologToCom_structads_caseignore_list : (structads_caseignore_list Prolog) -> comAds_caseignore_list Com.
    prologToCom_structads_octet_list : (structads_octet_list Prolog) -> comAds_octet_list Com.
    prologToCom_structlarge_integer : (structlarge_integer Prolog) -> comLarge_integer Com.
    prologToCom_structsystemtime : (structsystemtime Prolog) -> comSystemtime Com.
    prologToCom_structmidl___midl_itf_ads_0000_0000_0002 : (structmidl___midl_itf_ads_0000_0000_0002 Prolog)
        -> comMidl___midl_itf_ads_0000_0000_0002 Com.
    prologToCom_structmidl___midl_itf_ads_0000_0000_0003 : (structmidl___midl_itf_ads_0000_0000_0003 Prolog)
        -> comMidl___midl_itf_ads_0000_0000_0003 Com.
    prologToCom_structmidl___midl_itf_ads_0000_0000_0004 : (structmidl___midl_itf_ads_0000_0000_0004 Prolog)
        -> comMidl___midl_itf_ads_0000_0000_0004 Com.
    prologToCom_structmidl___midl_itf_ads_0000_0000_0005 : (structmidl___midl_itf_ads_0000_0000_0005 Prolog)
        -> comMidl___midl_itf_ads_0000_0000_0005 Com.
    prologToCom_structmidl___midl_itf_ads_0000_0000_0006 : (structmidl___midl_itf_ads_0000_0000_0006 Prolog)
        -> comMidl___midl_itf_ads_0000_0000_0006 Com.
    prologToCom_structmidl___midl_itf_ads_0000_0000_0007 : (structmidl___midl_itf_ads_0000_0000_0007 Prolog)
        -> comMidl___midl_itf_ads_0000_0000_0007 Com.
    prologToCom_structmidl___midl_itf_ads_0000_0000_0008 : (structmidl___midl_itf_ads_0000_0000_0008 Prolog)
        -> comMidl___midl_itf_ads_0000_0000_0008 Com.
    prologToCom_structmidl___midl_itf_ads_0000_0000_0009 : (structmidl___midl_itf_ads_0000_0000_0009 Prolog)
        -> comMidl___midl_itf_ads_0000_0000_0009 Com.
    prologToCom_structmidl___midl_itf_ads_0000_0000_0010 : (structmidl___midl_itf_ads_0000_0000_0010 Prolog)
        -> comMidl___midl_itf_ads_0000_0000_0010 Com.
    prologToCom_structmidl___midl_itf_ads_0000_0000_0011 : (structmidl___midl_itf_ads_0000_0000_0011 Prolog)
        -> comMidl___midl_itf_ads_0000_0000_0011 Com.
    prologToCom_structmidl___midl_itf_ads_0000_0000_0012 : (structmidl___midl_itf_ads_0000_0000_0012 Prolog)
        -> comMidl___midl_itf_ads_0000_0000_0012 Com.
    prologToCom_structmidl___midl_itf_ads_0000_0000_0013 : (structmidl___midl_itf_ads_0000_0000_0013 Prolog)
        -> comMidl___midl_itf_ads_0000_0000_0013 Com.
    prologToCom_structmidl___midl_itf_ads_0000_0000_0014 : (structmidl___midl_itf_ads_0000_0000_0014 Prolog)
        -> comMidl___midl_itf_ads_0000_0000_0014 Com.
    prologToCom_structmidl___midl_itf_ads_0000_0000_0015 : (structmidl___midl_itf_ads_0000_0000_0015 Prolog)
        -> comMidl___midl_itf_ads_0000_0000_0015 Com.
    prologToCom_structmidl___midl_itf_ads_0000_0000_0016 : (structmidl___midl_itf_ads_0000_0000_0016 Prolog)
        -> comMidl___midl_itf_ads_0000_0000_0016 Com.
    prologToCom_structmidl___midl_itf_ads_0000_0000_0017 : (structmidl___midl_itf_ads_0000_0000_0017 Prolog)
        -> comMidl___midl_itf_ads_0000_0000_0017 Com.
    prologToCom_structads_attr_def : (structads_attr_def Prolog) -> comAds_attr_def Com.
    prologToCom_structads_attr_info : (structads_attr_info Prolog) -> comAds_attr_info Com.
    prologToCom_structads_class_def : (structads_class_def Prolog) -> comAds_class_def Com.
    prologToCom_structads_object_info : (structads_object_info Prolog) -> comAds_object_info Com.
    prologToCom_structadsvalue : (structadsvalue Prolog) -> comAdsvalue Com.
    prologToCom_ads_search_column : (ads_search_column Prolog) -> comAds_search_column Com.
    prologToCom_ads_searchpref_info : (ads_searchpref_info Prolog) -> comAds_searchpref_info Com.

end class activeds_types
