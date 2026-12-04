/*****************************************************************************
% Copyright 2013PDC
******************************************************************************/

namespace wwPlatform

implement activeDS

constants
    activeDS_dll : string = "activeds.dll".

resolve
    adsGetObject externally from activeDS_dll

clauses
    translateName(SrcType, OutType, SrcName) = OutName :-
        Translator = nameTranslate::new(),
        Translator:init(ads_NAME_INITTYPE_GC, ""),
        Translator:set(SrcType, SrcName),
        OutName = Translator:get(OutType).

clauses
    translateName(SrcType, OutType, SrcName, UserNameWithDomain, Password) = OutName :-
        Translator = nameTranslate::new(),
        if [Domain, UserName] = string::split(UserNameWithDomain, "\\") then
        else
            UserName = UserNameWithDomain,
            Domain = ""
        end if,
        Translator:initEx(ads_NAME_INITTYPE_GC, "", UserName, Domain, Password),
        Translator:set(SrcType, SrcName),
        OutName = Translator:get(OutType).

end implement activeDS
