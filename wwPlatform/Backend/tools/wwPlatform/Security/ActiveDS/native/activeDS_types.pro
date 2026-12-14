/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

implement activeds_types

clauses
    comToProlog_structads_caseignore_list(Com, _) = uncheckedConvert(structads_caseignore_list, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structads_caseignore_list(Com, Release) = Prolog :-
        comAds_caseignore_list(CV1, CV2) = Com,
        PV1 = comToProlog_structads_caseignore_list(CV1, comMemory::subTerms2Release(Release)),
        PV2 = comMemory::freestring(CV2, comMemory::subTerms2Release(Release)),
        Prolog = structads_caseignore_list(PV1, PV2),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structads_caseignore_list(Prolog) = uncheckedConvert(comAds_caseignore_list, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structads_caseignore_list(Prolog) = Com :-
        structads_caseignore_list(PV1, PV2) = Prolog,
        CV1 = prologToCom_structads_caseignore_list(PV1),
        CV2 = comMemory::allocstring(PV2),
        Com = uncheckedConvert(comAds_caseignore_list, comMemory::taskMemAlloc(sizeOfDomain(comAds_caseignore_list))),
        comMemory::copy(Com, comAds_caseignore_list(CV1, CV2), sizeOfDomain(comAds_caseignore_list)).

clauses
    comToProlog_structads_octet_list(Com, _) = uncheckedConvert(structads_octet_list, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structads_octet_list(Com, Release) = Prolog :-
        comAds_octet_list(CV1, V2, V3) = Com,
        PV1 = comToProlog_structads_octet_list(CV1, comMemory::subTerms2Release(Release)),
        Prolog = structads_octet_list(PV1, V2, V3),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structads_octet_list(Prolog) = uncheckedConvert(comAds_octet_list, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structads_octet_list(Prolog) = Com :-
        structads_octet_list(PV1, V2, V3) = Prolog,
        CV1 = prologToCom_structads_octet_list(PV1),
        Com = uncheckedConvert(comAds_octet_list, comMemory::taskMemAlloc(sizeOfDomain(comAds_octet_list))),
        comMemory::copy(Com, comAds_octet_list(CV1, V2, V3), sizeOfDomain(comAds_octet_list)).

clauses
    comToProlog_structlarge_integer(Com, _) = uncheckedConvert(structlarge_integer, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structlarge_integer(Com, Release) = Prolog :-
        comLarge_integer(V1) = Com,
        Prolog = structlarge_integer(V1),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structlarge_integer(Prolog) = uncheckedConvert(comLarge_integer, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structlarge_integer(Prolog) = Com :-
        structlarge_integer(V1) = Prolog,
        Com = uncheckedConvert(comLarge_integer, comMemory::taskMemAlloc(sizeOfDomain(comLarge_integer))),
        comMemory::copy(Com, comLarge_integer(V1), sizeOfDomain(comLarge_integer)).

clauses
    comToProlog_structsystemtime(Com, _) = uncheckedConvert(structsystemtime, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structsystemtime(Com, Release) = Prolog :-
        comSystemtime(V1, V2, V3, V4, V5, V6, V7, V8) = Com,
        Prolog = structsystemtime(V1, V2, V3, V4, V5, V6, V7, V8),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structsystemtime(Prolog) = uncheckedConvert(comSystemtime, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structsystemtime(Prolog) = Com :-
        structsystemtime(V1, V2, V3, V4, V5, V6, V7, V8) = Prolog,
        Com = uncheckedConvert(comSystemtime, comMemory::taskMemAlloc(sizeOfDomain(comSystemtime))),
        comMemory::copy(Com, comSystemtime(V1, V2, V3, V4, V5, V6, V7, V8), sizeOfDomain(comSystemtime)).

clauses
    comToProlog_structmidl___midl_itf_ads_0000_0000_0002(Com, _) = uncheckedConvert(structmidl___midl_itf_ads_0000_0000_0002, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structmidl___midl_itf_ads_0000_0000_0002(Com, Release) = Prolog :-
        comMidl___midl_itf_ads_0000_0000_0002(V1, V2) = Com,
        Prolog = structmidl___midl_itf_ads_0000_0000_0002(V1, V2),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structmidl___midl_itf_ads_0000_0000_0002(Prolog) = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0002, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structmidl___midl_itf_ads_0000_0000_0002(Prolog) = Com :-
        structmidl___midl_itf_ads_0000_0000_0002(V1, V2) = Prolog,
        Com = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0002, comMemory::taskMemAlloc(sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0002))),
        comMemory::copy(Com, comMidl___midl_itf_ads_0000_0000_0002(V1, V2), sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0002)).

clauses
    comToProlog_structmidl___midl_itf_ads_0000_0000_0003(Com, _) = uncheckedConvert(structmidl___midl_itf_ads_0000_0000_0003, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structmidl___midl_itf_ads_0000_0000_0003(Com, Release) = Prolog :-
        comMidl___midl_itf_ads_0000_0000_0003(V1, V2) = Com,
        Prolog = structmidl___midl_itf_ads_0000_0000_0003(V1, V2),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structmidl___midl_itf_ads_0000_0000_0003(Prolog) = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0003, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structmidl___midl_itf_ads_0000_0000_0003(Prolog) = Com :-
        structmidl___midl_itf_ads_0000_0000_0003(V1, V2) = Prolog,
        Com = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0003, comMemory::taskMemAlloc(sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0003))),
        comMemory::copy(Com, comMidl___midl_itf_ads_0000_0000_0003(V1, V2), sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0003)).

clauses
    comToProlog_structmidl___midl_itf_ads_0000_0000_0004(Com, _) = uncheckedConvert(structmidl___midl_itf_ads_0000_0000_0004, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structmidl___midl_itf_ads_0000_0000_0004(Com, Release) = Prolog :-
        comMidl___midl_itf_ads_0000_0000_0004(V1, V2) = Com,
        Prolog = structmidl___midl_itf_ads_0000_0000_0004(V1, V2),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structmidl___midl_itf_ads_0000_0000_0004(Prolog) = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0004, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structmidl___midl_itf_ads_0000_0000_0004(Prolog) = Com :-
        structmidl___midl_itf_ads_0000_0000_0004(V1, V2) = Prolog,
        Com = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0004, comMemory::taskMemAlloc(sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0004))),
        comMemory::copy(Com, comMidl___midl_itf_ads_0000_0000_0004(V1, V2), sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0004)).

clauses
    comToProlog_structmidl___midl_itf_ads_0000_0000_0005(Com, _) = uncheckedConvert(structmidl___midl_itf_ads_0000_0000_0005, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structmidl___midl_itf_ads_0000_0000_0005(Com, Release) = Prolog :-
        comMidl___midl_itf_ads_0000_0000_0005(V1, CV2, CV3) = Com,
        PV2 = comMemory::freestring(CV2, comMemory::subTerms2Release(Release)),
        PV3 = comMemory::freestring(CV3, comMemory::subTerms2Release(Release)),
        Prolog = structmidl___midl_itf_ads_0000_0000_0005(V1, PV2, PV3),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structmidl___midl_itf_ads_0000_0000_0005(Prolog) = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0005, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structmidl___midl_itf_ads_0000_0000_0005(Prolog) = Com :-
        structmidl___midl_itf_ads_0000_0000_0005(V1, PV2, PV3) = Prolog,
        CV2 = comMemory::allocstring(PV2),
        CV3 = comMemory::allocstring(PV3),
        Com = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0005, comMemory::taskMemAlloc(sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0005))),
        comMemory::copy(Com, comMidl___midl_itf_ads_0000_0000_0005(V1, CV2, CV3), sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0005)).

clauses
    comToProlog_structmidl___midl_itf_ads_0000_0000_0006(Com, _) = uncheckedConvert(structmidl___midl_itf_ads_0000_0000_0006, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structmidl___midl_itf_ads_0000_0000_0006(Com, Release) = Prolog :-
        comMidl___midl_itf_ads_0000_0000_0006(V1) = Com,
        Prolog = structmidl___midl_itf_ads_0000_0000_0006(V1),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structmidl___midl_itf_ads_0000_0000_0006(Prolog) = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0006, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structmidl___midl_itf_ads_0000_0000_0006(Prolog) = Com :-
        structmidl___midl_itf_ads_0000_0000_0006(V1) = Prolog,
        Com = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0006, comMemory::taskMemAlloc(sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0006))),
        comMemory::copy(Com, comMidl___midl_itf_ads_0000_0000_0006(V1), sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0006)).

clauses
    comToProlog_structmidl___midl_itf_ads_0000_0000_0007(Com, _) = uncheckedConvert(structmidl___midl_itf_ads_0000_0000_0007, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structmidl___midl_itf_ads_0000_0000_0007(Com, Release) = Prolog :-
        comMidl___midl_itf_ads_0000_0000_0007(V1, V2) = Com,
        Prolog = structmidl___midl_itf_ads_0000_0000_0007(V1, V2),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structmidl___midl_itf_ads_0000_0000_0007(Prolog) = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0007, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structmidl___midl_itf_ads_0000_0000_0007(Prolog) = Com :-
        structmidl___midl_itf_ads_0000_0000_0007(V1, V2) = Prolog,
        Com = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0007, comMemory::taskMemAlloc(sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0007))),
        comMemory::copy(Com, comMidl___midl_itf_ads_0000_0000_0007(V1, V2), sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0007)).

clauses
    comToProlog_structmidl___midl_itf_ads_0000_0000_0008(Com, _) = uncheckedConvert(structmidl___midl_itf_ads_0000_0000_0008, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structmidl___midl_itf_ads_0000_0000_0008(Com, Release) = Prolog :-
        comMidl___midl_itf_ads_0000_0000_0008(V1, CV2) = Com,
        PV2 = comMemory::freestring(CV2, comMemory::subTerms2Release(Release)),
        Prolog = structmidl___midl_itf_ads_0000_0000_0008(V1, PV2),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structmidl___midl_itf_ads_0000_0000_0008(Prolog) = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0008, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structmidl___midl_itf_ads_0000_0000_0008(Prolog) = Com :-
        structmidl___midl_itf_ads_0000_0000_0008(V1, PV2) = Prolog,
        CV2 = comMemory::allocstring(PV2),
        Com = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0008, comMemory::taskMemAlloc(sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0008))),
        comMemory::copy(Com, comMidl___midl_itf_ads_0000_0000_0008(V1, CV2), sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0008)).

clauses
    comToProlog_structmidl___midl_itf_ads_0000_0000_0009(Com, _) = uncheckedConvert(structmidl___midl_itf_ads_0000_0000_0009, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structmidl___midl_itf_ads_0000_0000_0009(Com, Release) = Prolog :-
        comMidl___midl_itf_ads_0000_0000_0009(CV1, V2, V3) = Com,
        PV1 = comMemory::freestring(CV1, comMemory::subTerms2Release(Release)),
        Prolog = structmidl___midl_itf_ads_0000_0000_0009(PV1, V2, V3),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structmidl___midl_itf_ads_0000_0000_0009(Prolog) = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0009, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structmidl___midl_itf_ads_0000_0000_0009(Prolog) = Com :-
        structmidl___midl_itf_ads_0000_0000_0009(PV1, V2, V3) = Prolog,
        CV1 = comMemory::allocstring(PV1),
        Com = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0009, comMemory::taskMemAlloc(sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0009))),
        comMemory::copy(Com, comMidl___midl_itf_ads_0000_0000_0009(CV1, V2, V3), sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0009)).

clauses
    comToProlog_structmidl___midl_itf_ads_0000_0000_0010(Com, _) = uncheckedConvert(structmidl___midl_itf_ads_0000_0000_0010, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structmidl___midl_itf_ads_0000_0000_0010(Com, Release) = Prolog :-
        comMidl___midl_itf_ads_0000_0000_0010(CV1, V2) = Com,
        PV1 = comMemory::freestring(CV1, comMemory::subTerms2Release(Release)),
        Prolog = structmidl___midl_itf_ads_0000_0000_0010(PV1, V2),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structmidl___midl_itf_ads_0000_0000_0010(Prolog) = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0010, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structmidl___midl_itf_ads_0000_0000_0010(Prolog) = Com :-
        structmidl___midl_itf_ads_0000_0000_0010(PV1, V2) = Prolog,
        CV1 = comMemory::allocstring(PV1),
        Com = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0010, comMemory::taskMemAlloc(sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0010))),
        comMemory::copy(Com, comMidl___midl_itf_ads_0000_0000_0010(CV1, V2), sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0010)).

clauses
    comToProlog_structmidl___midl_itf_ads_0000_0000_0011(Com, _) = uncheckedConvert(structmidl___midl_itf_ads_0000_0000_0011, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structmidl___midl_itf_ads_0000_0000_0011(Com, Release) = Prolog :-
        comMidl___midl_itf_ads_0000_0000_0011(V1, V2, V3) = Com,
        Prolog = structmidl___midl_itf_ads_0000_0000_0011(V1, V2, V3),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structmidl___midl_itf_ads_0000_0000_0011(Prolog) = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0011, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structmidl___midl_itf_ads_0000_0000_0011(Prolog) = Com :-
        structmidl___midl_itf_ads_0000_0000_0011(V1, V2, V3) = Prolog,
        Com = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0011, comMemory::taskMemAlloc(sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0011))),
        comMemory::copy(Com, comMidl___midl_itf_ads_0000_0000_0011(V1, V2, V3), sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0011)).

clauses
    comToProlog_structmidl___midl_itf_ads_0000_0000_0012(Com, _) = uncheckedConvert(structmidl___midl_itf_ads_0000_0000_0012, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structmidl___midl_itf_ads_0000_0000_0012(Com, Release) = Prolog :-
        comMidl___midl_itf_ads_0000_0000_0012(CV1, V2, V3, V4, CV5) = Com,
        PV1 = comMemory::freestring(CV1, comMemory::subTerms2Release(Release)),
        PV5 = comToProlog_structmidl___midl_itf_ads_0000_0000_0011(CV5, comMemory::subTerms2Release(Release)),
        Prolog = structmidl___midl_itf_ads_0000_0000_0012(PV1, V2, V3, V4, PV5),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structmidl___midl_itf_ads_0000_0000_0012(Prolog) = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0012, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structmidl___midl_itf_ads_0000_0000_0012(Prolog) = Com :-
        structmidl___midl_itf_ads_0000_0000_0012(PV1, V2, V3, V4, PV5) = Prolog,
        CV1 = comMemory::allocstring(PV1),
        CV5 = prologToCom_structmidl___midl_itf_ads_0000_0000_0011(PV5),
        Com = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0012, comMemory::taskMemAlloc(sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0012))),
        comMemory::copy(Com, comMidl___midl_itf_ads_0000_0000_0012(CV1, V2, V3, V4, CV5), sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0012)).

clauses
    comToProlog_structmidl___midl_itf_ads_0000_0000_0013(Com, _) = uncheckedConvert(structmidl___midl_itf_ads_0000_0000_0013, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structmidl___midl_itf_ads_0000_0000_0013(Com, Release) = Prolog :-
        comMidl___midl_itf_ads_0000_0000_0013(CV1, V2, V3) = Com,
        PV1 = comMemory::freestring(CV1, comMemory::subTerms2Release(Release)),
        Prolog = structmidl___midl_itf_ads_0000_0000_0013(PV1, V2, V3),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structmidl___midl_itf_ads_0000_0000_0013(Prolog) = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0013, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structmidl___midl_itf_ads_0000_0000_0013(Prolog) = Com :-
        structmidl___midl_itf_ads_0000_0000_0013(PV1, V2, V3) = Prolog,
        CV1 = comMemory::allocstring(PV1),
        Com = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0013, comMemory::taskMemAlloc(sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0013))),
        comMemory::copy(Com, comMidl___midl_itf_ads_0000_0000_0013(CV1, V2, V3), sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0013)).

clauses
    comToProlog_structmidl___midl_itf_ads_0000_0000_0014(Com, _) = uncheckedConvert(structmidl___midl_itf_ads_0000_0000_0014, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structmidl___midl_itf_ads_0000_0000_0014(Com, Release) = Prolog :-
        comMidl___midl_itf_ads_0000_0000_0014(CV1, V2) = Com,
        PV1 = comMemory::freestring(CV1, comMemory::subTerms2Release(Release)),
        Prolog = structmidl___midl_itf_ads_0000_0000_0014(PV1, V2),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structmidl___midl_itf_ads_0000_0000_0014(Prolog) = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0014, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structmidl___midl_itf_ads_0000_0000_0014(Prolog) = Com :-
        structmidl___midl_itf_ads_0000_0000_0014(PV1, V2) = Prolog,
        CV1 = comMemory::allocstring(PV1),
        Com = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0014, comMemory::taskMemAlloc(sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0014))),
        comMemory::copy(Com, comMidl___midl_itf_ads_0000_0000_0014(CV1, V2), sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0014)).

clauses
    comToProlog_structmidl___midl_itf_ads_0000_0000_0015(Com, _) = uncheckedConvert(structmidl___midl_itf_ads_0000_0000_0015, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structmidl___midl_itf_ads_0000_0000_0015(Com, Release) = Prolog :-
        comMidl___midl_itf_ads_0000_0000_0015(V1, V2, CV3) = Com,
        PV3 = comMemory::freestring(CV3, comMemory::subTerms2Release(Release)),
        Prolog = structmidl___midl_itf_ads_0000_0000_0015(V1, V2, PV3),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structmidl___midl_itf_ads_0000_0000_0015(Prolog) = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0015, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structmidl___midl_itf_ads_0000_0000_0015(Prolog) = Com :-
        structmidl___midl_itf_ads_0000_0000_0015(V1, V2, PV3) = Prolog,
        CV3 = comMemory::allocstring(PV3),
        Com = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0015, comMemory::taskMemAlloc(sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0015))),
        comMemory::copy(Com, comMidl___midl_itf_ads_0000_0000_0015(V1, V2, CV3), sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0015)).

clauses
    comToProlog_structmidl___midl_itf_ads_0000_0000_0016(Com, _) = uncheckedConvert(structmidl___midl_itf_ads_0000_0000_0016, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structmidl___midl_itf_ads_0000_0000_0016(Com, Release) = Prolog :-
        comMidl___midl_itf_ads_0000_0000_0016(CV1, CV2) = Com,
        PV1 = comMemory::freestring(CV1, comMemory::subTerms2Release(Release)),
        PV2 = comMemory::freestring(CV2, comMemory::subTerms2Release(Release)),
        Prolog = structmidl___midl_itf_ads_0000_0000_0016(PV1, PV2),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structmidl___midl_itf_ads_0000_0000_0016(Prolog) = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0016, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structmidl___midl_itf_ads_0000_0000_0016(Prolog) = Com :-
        structmidl___midl_itf_ads_0000_0000_0016(PV1, PV2) = Prolog,
        CV1 = comMemory::allocstring(PV1),
        CV2 = comMemory::allocstring(PV2),
        Com = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0016, comMemory::taskMemAlloc(sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0016))),
        comMemory::copy(Com, comMidl___midl_itf_ads_0000_0000_0016(CV1, CV2), sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0016)).

clauses
    comToProlog_structmidl___midl_itf_ads_0000_0000_0017(Com, _) = uncheckedConvert(structmidl___midl_itf_ads_0000_0000_0017, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structmidl___midl_itf_ads_0000_0000_0017(Com, Release) = Prolog :-
        comMidl___midl_itf_ads_0000_0000_0017(CV1, CV2, CV3, CV4, CV5, V6, V7, CV8, CV9, CV10, CV11, CV12, CV13, CV14, CV15, CV16, CV17, CV18, CV19,
                CV20, CV21, CV22, CV23, CV24, CV25, CV26, CV27)
            = Com,
        PV1 = comMemory::freestring(CV1, comMemory::subTerms2Release(Release)),
        PV2 = comMemory::freestring(CV2, comMemory::subTerms2Release(Release)),
        PV3 = comMemory::freestring(CV3, comMemory::subTerms2Release(Release)),
        PV4 = comMemory::freestring(CV4, comMemory::subTerms2Release(Release)),
        PV5 = comMemory::freestring(CV5, comMemory::subTerms2Release(Release)),
        PV8 = comToProlog_structmidl___midl_itf_ads_0000_0000_0002(CV8, comMemory::release2SubTerms(Release)),
        PV9 = comToProlog_structsystemtime(CV9, comMemory::release2SubTerms(Release)),
        PV10 = comToProlog_structlarge_integer(CV10, comMemory::release2SubTerms(Release)),
        PV11 = comMemory::freestring(CV11, comMemory::subTerms2Release(Release)),
        PV12 = comToProlog_structmidl___midl_itf_ads_0000_0000_0004(CV12, comMemory::release2SubTerms(Release)),
        PV13 = comToProlog_structads_caseignore_list(CV13, comMemory::subTerms2Release(Release)),
        PV14 = comToProlog_structads_octet_list(CV14, comMemory::subTerms2Release(Release)),
        PV15 = comToProlog_structmidl___midl_itf_ads_0000_0000_0005(CV15, comMemory::subTerms2Release(Release)),
        PV16 = comToProlog_structmidl___midl_itf_ads_0000_0000_0006(CV16, comMemory::subTerms2Release(Release)),
        PV17 = comToProlog_structmidl___midl_itf_ads_0000_0000_0007(CV17, comMemory::release2SubTerms(Release)),
        PV18 = comToProlog_structmidl___midl_itf_ads_0000_0000_0008(CV18, comMemory::release2SubTerms(Release)),
        PV19 = comToProlog_structmidl___midl_itf_ads_0000_0000_0009(CV19, comMemory::subTerms2Release(Release)),
        PV20 = comToProlog_structmidl___midl_itf_ads_0000_0000_0010(CV20, comMemory::release2SubTerms(Release)),
        PV21 = comToProlog_structmidl___midl_itf_ads_0000_0000_0011(CV21, comMemory::subTerms2Release(Release)),
        PV22 = comToProlog_structmidl___midl_itf_ads_0000_0000_0012(CV22, comMemory::subTerms2Release(Release)),
        PV23 = comToProlog_structmidl___midl_itf_ads_0000_0000_0013(CV23, comMemory::subTerms2Release(Release)),
        PV24 = comToProlog_structmidl___midl_itf_ads_0000_0000_0014(CV24, comMemory::release2SubTerms(Release)),
        PV25 = comToProlog_structmidl___midl_itf_ads_0000_0000_0003(CV25, comMemory::release2SubTerms(Release)),
        PV26 = comToProlog_structmidl___midl_itf_ads_0000_0000_0015(CV26, comMemory::subTerms2Release(Release)),
        PV27 = comToProlog_structmidl___midl_itf_ads_0000_0000_0016(CV27, comMemory::subTerms2Release(Release)),
        Prolog =
            structmidl___midl_itf_ads_0000_0000_0017(PV1, PV2, PV3, PV4, PV5, V6, V7, PV8, PV9, PV10, PV11, PV12, PV13, PV14, PV15, PV16, PV17, PV18,
                PV19, PV20, PV21, PV22, PV23, PV24, PV25, PV26, PV27),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structmidl___midl_itf_ads_0000_0000_0017(Prolog) = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0017, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structmidl___midl_itf_ads_0000_0000_0017(Prolog) = Com :-
        structmidl___midl_itf_ads_0000_0000_0017(PV1, PV2, PV3, PV4, PV5, V6, V7, PV8, PV9, PV10, PV11, PV12, PV13, PV14, PV15, PV16, PV17, PV18,
                PV19, PV20, PV21, PV22, PV23, PV24, PV25, PV26, PV27)
            = Prolog,
        CV1 = comMemory::allocstring(PV1),
        CV2 = comMemory::allocstring(PV2),
        CV3 = comMemory::allocstring(PV3),
        CV4 = comMemory::allocstring(PV4),
        CV5 = comMemory::allocstring(PV5),
        CV8 = prologToCom_structmidl___midl_itf_ads_0000_0000_0002(PV8),
        CV9 = prologToCom_structsystemtime(PV9),
        CV10 = prologToCom_structlarge_integer(PV10),
        CV11 = comMemory::allocstring(PV11),
        CV12 = prologToCom_structmidl___midl_itf_ads_0000_0000_0004(PV12),
        CV13 = prologToCom_structads_caseignore_list(PV13),
        CV14 = prologToCom_structads_octet_list(PV14),
        CV15 = prologToCom_structmidl___midl_itf_ads_0000_0000_0005(PV15),
        CV16 = prologToCom_structmidl___midl_itf_ads_0000_0000_0006(PV16),
        CV17 = prologToCom_structmidl___midl_itf_ads_0000_0000_0007(PV17),
        CV18 = prologToCom_structmidl___midl_itf_ads_0000_0000_0008(PV18),
        CV19 = prologToCom_structmidl___midl_itf_ads_0000_0000_0009(PV19),
        CV20 = prologToCom_structmidl___midl_itf_ads_0000_0000_0010(PV20),
        CV21 = prologToCom_structmidl___midl_itf_ads_0000_0000_0011(PV21),
        CV22 = prologToCom_structmidl___midl_itf_ads_0000_0000_0012(PV22),
        CV23 = prologToCom_structmidl___midl_itf_ads_0000_0000_0013(PV23),
        CV24 = prologToCom_structmidl___midl_itf_ads_0000_0000_0014(PV24),
        CV25 = prologToCom_structmidl___midl_itf_ads_0000_0000_0003(PV25),
        CV26 = prologToCom_structmidl___midl_itf_ads_0000_0000_0015(PV26),
        CV27 = prologToCom_structmidl___midl_itf_ads_0000_0000_0016(PV27),
        Com = uncheckedConvert(comMidl___midl_itf_ads_0000_0000_0017, comMemory::taskMemAlloc(sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0017))),
        comMemory::copy(Com,
            comMidl___midl_itf_ads_0000_0000_0017(CV1, CV2, CV3, CV4, CV5, V6, V7, CV8, CV9, CV10, CV11, CV12, CV13, CV14, CV15, CV16, CV17, CV18,
                CV19, CV20, CV21, CV22, CV23, CV24, CV25, CV26, CV27),
            sizeOfDomain(comMidl___midl_itf_ads_0000_0000_0017)).

clauses
    comToProlog_structads_attr_def(Com, _) = uncheckedConvert(structads_attr_def, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structads_attr_def(Com, Release) = Prolog :-
        comAds_attr_def(CV1, V2, V3, V4, V5) = Com,
        PV1 = comMemory::freestring(CV1, comMemory::subTerms2Release(Release)),
        Prolog = structads_attr_def(PV1, V2, V3, V4, V5),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structads_attr_def(Prolog) = uncheckedConvert(comAds_attr_def, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structads_attr_def(Prolog) = Com :-
        structads_attr_def(PV1, V2, V3, V4, V5) = Prolog,
        CV1 = comMemory::allocstring(PV1),
        Com = uncheckedConvert(comAds_attr_def, comMemory::taskMemAlloc(sizeOfDomain(comAds_attr_def))),
        comMemory::copy(Com, comAds_attr_def(CV1, V2, V3, V4, V5), sizeOfDomain(comAds_attr_def)).

clauses
    comToProlog_structads_attr_info(Com, _) = uncheckedConvert(structads_attr_info, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structads_attr_info(Com, Release) = Prolog :-
        comAds_attr_info(CV1, V2, V3, CV4, V5) = Com,
        PV1 = comMemory::freestring(CV1, comMemory::subTerms2Release(Release)),
        PV4 = comToProlog_structadsvalue(CV4, comMemory::subTerms2Release(Release)),
        Prolog = structads_attr_info(PV1, V2, V3, PV4, V5),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structads_attr_info(Prolog) = uncheckedConvert(comAds_attr_info, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structads_attr_info(Prolog) = Com :-
        structads_attr_info(PV1, V2, V3, PV4, V5) = Prolog,
        CV1 = comMemory::allocstring(PV1),
        CV4 = prologToCom_structadsvalue(PV4),
        Com = uncheckedConvert(comAds_attr_info, comMemory::taskMemAlloc(sizeOfDomain(comAds_attr_info))),
        comMemory::copy(Com, comAds_attr_info(CV1, V2, V3, CV4, V5), sizeOfDomain(comAds_attr_info)).

clauses
    comToProlog_structads_class_def(Com, _) = uncheckedConvert(structads_class_def, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structads_class_def(Com, Release) = Prolog :-
        comAds_class_def(CV1, V2, CV3, V4, CV5, V6, CV7, V8, CV9, V10) = Com,
        PV1 = comMemory::freestring(CV1, comMemory::subTerms2Release(Release)),
        CV3 = activeds_types::pString(PCV3),
        CV5 = activeds_types::pPString(activeds_types::pString(PCV5)),
        CV7 = activeds_types::pPString(activeds_types::pString(PCV7)),
        CV9 = activeds_types::pPString(activeds_types::pString(PCV9)),
        PV3 = comMemory::freestring(PCV3, comMemory::subTerms2Release(Release)),
        PV5 = comMemory::freestring(PCV5, comMemory::subTerms2Release(Release)),
        PV7 = comMemory::freestring(PCV7, comMemory::subTerms2Release(Release)),
        PV9 = comMemory::freestring(PCV9, comMemory::subTerms2Release(Release)),
        Prolog =
            structads_class_def(PV1, V2, activeds_types::pString(PV3), V4, activeds_types::pPString(activeds_types::pString(PV5)), V6,
                activeds_types::pPString(activeds_types::pString(PV7)), V8, activeds_types::pPString(activeds_types::pString(PV9)), V10),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structads_class_def(Prolog) = uncheckedConvert(comAds_class_def, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structads_class_def(Prolog) = Com :-
        structads_class_def(PV1, V2, PV3, V4, PV5, V6, PV7, V8, PV9, V10) = Prolog,
        PV3 = activeds_types::pString(SV3),
        PV5 = activeds_types::pPString(activeds_types::pString(SV5)),
        PV7 = activeds_types::pPString(activeds_types::pString(SV7)),
        PV9 = activeds_types::pPString(activeds_types::pString(SV9)),
        CV1 = comMemory::allocstring(PV1),
        CV3 = comMemory::allocstring(SV3),
        CV5 = comMemory::allocstring(SV5),
        CV7 = comMemory::allocstring(SV7),
        CV9 = comMemory::allocstring(SV9),
        Com = uncheckedConvert(comAds_class_def, comMemory::taskMemAlloc(sizeOfDomain(comAds_class_def))),
        comMemory::copy(Com,
            comAds_class_def(CV1, V2, activeds_types::pString(CV3), V4, activeds_types::pPString(activeds_types::pString(CV5)), V6,
                activeds_types::pPString(activeds_types::pString(CV7)), V8, activeds_types::pPString(activeds_types::pString(CV9)), V10),
            sizeOfDomain(comAds_class_def)).

clauses
    comToProlog_structads_object_info(Com, _) = uncheckedConvert(structads_object_info, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structads_object_info(Com, Release) = Prolog :-
        comAds_object_info(CV1, CV2, CV3, CV4, CV5) = Com,
        PV1 = comMemory::freestring(CV1, comMemory::subTerms2Release(Release)),
        PV2 = comMemory::freestring(CV2, comMemory::subTerms2Release(Release)),
        PV3 = comMemory::freestring(CV3, comMemory::subTerms2Release(Release)),
        PV4 = comMemory::freestring(CV4, comMemory::subTerms2Release(Release)),
        PV5 = comMemory::freestring(CV5, comMemory::subTerms2Release(Release)),
        Prolog = structads_object_info(PV1, PV2, PV3, PV4, PV5),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structads_object_info(Prolog) = uncheckedConvert(comAds_object_info, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structads_object_info(Prolog) = Com :-
        structads_object_info(PV1, PV2, PV3, PV4, PV5) = Prolog,
        CV1 = comMemory::allocstring(PV1),
        CV2 = comMemory::allocstring(PV2),
        CV3 = comMemory::allocstring(PV3),
        CV4 = comMemory::allocstring(PV4),
        CV5 = comMemory::allocstring(PV5),
        Com = uncheckedConvert(comAds_object_info, comMemory::taskMemAlloc(sizeOfDomain(comAds_object_info))),
        comMemory::copy(Com, comAds_object_info(CV1, CV2, CV3, CV4, CV5), sizeOfDomain(comAds_object_info)).

clauses
    comToProlog_structadsvalue(Com, _) = uncheckedConvert(structadsvalue, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_structadsvalue(Com, Release) = Prolog :-
        comAdsvalue(V1, CV2) = Com,
        PV2 = comToProlog_structmidl___midl_itf_ads_0000_0000_0017(CV2, comMemory::release2SubTerms(Release)),
        Prolog = structadsvalue(V1, PV2),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_structadsvalue(Prolog) = uncheckedConvert(comAdsvalue, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_structadsvalue(Prolog) = Com :-
        structadsvalue(V1, PV2) = Prolog,
        CV2 = prologToCom_structmidl___midl_itf_ads_0000_0000_0017(PV2),
        Com = uncheckedConvert(comAdsvalue, comMemory::taskMemAlloc(sizeOfDomain(comAdsvalue))),
        comMemory::copy(Com, comAdsvalue(V1, CV2), sizeOfDomain(comAdsvalue)).

clauses
    comToProlog_ads_search_column(Com, _) = uncheckedConvert(ads_search_column, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_ads_search_column(Com, Release) = Prolog :-
        comAds_search_column(CV1, V2, CV3, V4, V5) = Com,
        PV1 = comMemory::freestring(CV1, comMemory::subTerms2Release(Release)),
        PV3 = comToProlog_structadsvalue(CV3, comMemory::subTerms2Release(Release)),
        Prolog = ads_search_column(PV1, V2, PV3, V4, V5),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_ads_search_column(Prolog) = uncheckedConvert(comAds_search_column, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_ads_search_column(Prolog) = Com :-
        ads_search_column(PV1, V2, PV3, V4, V5) = Prolog,
        CV1 = comMemory::allocstring(PV1),
        CV3 = prologToCom_structadsvalue(PV3),
        Com = uncheckedConvert(comAds_search_column, comMemory::taskMemAlloc(sizeOfDomain(comAds_search_column))),
        comMemory::copy(Com, comAds_search_column(CV1, V2, CV3, V4, V5), sizeOfDomain(comAds_search_column)).

clauses
    comToProlog_ads_searchpref_info(Com, _) = uncheckedConvert(ads_searchpref_info, ::null) :-
        memory::isNull(Com),
        !.

    comToProlog_ads_searchpref_info(Com, Release) = Prolog :-
        comAds_searchpref_info(V1, CV2, V3) = Com,
        PV2 = comToProlog_structadsvalue(CV2, comMemory::release2SubTerms(Release)),
        Prolog = ads_searchpref_info(V1, PV2, V3),
        comMemory::taskMemFree(Com, Release).

clauses
    prologToCom_ads_searchpref_info(Prolog) = uncheckedConvert(comAds_searchpref_info, ::null) :-
        memory::isNull(Prolog),
        !.

    prologToCom_ads_searchpref_info(Prolog) = Com :-
        ads_searchpref_info(V1, PV2, V3) = Prolog,
        CV2 = prologToCom_structadsvalue(PV2),
        Com = uncheckedConvert(comAds_searchpref_info, comMemory::taskMemAlloc(sizeOfDomain(comAds_searchpref_info))),
        comMemory::copy(Com, comAds_searchpref_info(V1, CV2, V3), sizeOfDomain(comAds_searchpref_info)).

end implement activeds_types
