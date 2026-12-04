/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iDirectorySearch_native supports iUnknown
    open activeds_types

constants
    iid : comDomains::nativeIID = core::nativeGuid(0x109BA8EC, 0x92F0, 0x11D0, 0xA7, 0x90, 0x00, 0xC0, 0x4F, 0xD8, 0xD5, 0xA8).
    % {109BA8EC-92F0-11D0-A790-00C04FD8D5A8}

predicates
    setSearchPreference : (comAds_searchpref_info PSearchPrefs, unsigned DwNumPrefs) -> core::hResult HResult language stdcall.

predicates
    executeSearch : (string PszSearchFilter, pString PAttributeNames, unsigned DwNumberAttributes, pointer PhSearchResult [out])
        -> core::hResult HResult language stdcall.

predicates
    abandonSearch : (pointer PhSearchResult) -> core::hResult HResult language stdcall.

predicates
    getFirstRow : (pointer HSearchResult) -> core::hResult HResult language stdcall.

predicates
    getNextRow : (pointer HSearchResult) -> core::hResult HResult language stdcall.

predicates
    getPreviousRow : (pointer HSearchResult) -> core::hResult HResult language stdcall.

predicates
    getNextColumnName : (pointer HSearchHandle, string PpszColumnName [out]) -> core::hResult HResult language stdcall.

predicates
    getColumn : (pointer HSearchResult, string SzColumnName, comAds_search_column PSearchColumn) -> core::hResult HResult language stdcall.

predicates
    freeColumn : (comAds_search_column PSearchColumn) -> core::hResult HResult language stdcall.

predicates
    closeSearchHandle : (pointer HSearchResult) -> core::hResult HResult language stdcall.

end interface iDirectorySearch_native
