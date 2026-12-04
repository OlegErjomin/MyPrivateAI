/*****************************************************************************
% Copyright 2013PDC
******************************************************************************/

namespace wwPlatform

class activeDS
    open core

predicates
    adsGetObject : (string Path, core::nativeGuid RIID, iUnknown RequestedInterface [out]) -> core::hResult Hresult language stdcall as "ADsGetObject".

constants
    ads_NAME_INITTYPE_DOMAIN = 1.
    ads_NAME_INITTYPE_SERVER = 2.
    ads_NAME_INITTYPE_GC = 3.

constants
    ads_NAME_TYPE_1779 = 1.
    ads_NAME_TYPE_CANONICAL = 2.
    ads_NAME_TYPE_NT4 = 3.
    ads_NAME_TYPE_DISPLAY = 4.
    ads_NAME_TYPE_DOMAIN_SIMPLE = 5.
    ads_NAME_TYPE_ENTERPRISE_SIMPLE = 6.
    ads_NAME_TYPE_GUID = 7.
    ads_NAME_TYPE_UNKNOWN = 8.
    ads_NAME_TYPE_USER_PRINCIPAL_NAME = 9.
    ads_NAME_TYPE_CANONICAL_EX = 10.
    ads_NAME_TYPE_SERVICE_PRINCIPAL_NAME = 11.
    ads_NAME_TYPE_SID_OR_SID_HISTORY_NAME = 12.

predicates
    translateName : (integer SrcType, integer OutType, string SrcName) -> string OutName.
    translateName : (integer SrcType, integer OutType, string SrcName, string UserName, string Password) -> string OutName.

end class activeDS
