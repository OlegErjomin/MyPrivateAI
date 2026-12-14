/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsSyntax_native supports iADs_native

constants
    iid : comDomains::nativeIID = core::nativeGuid(0xC8F93DD2, 0x4AE0, 0x11CF, 0x9E, 0x73, 0x00, 0xAA, 0x00, 0x4A, 0x56, 0x91).
    % {C8F93DD2-4AE0-11CF-9E73-00AA004A5691}

predicates
    oleAutoDataType_get : (integer Retval [out]) -> core::hResult HResult language stdcall.

predicates
    oleAutoDataType_put : (integer Retval) -> core::hResult HResult language stdcall.

end interface iADsSyntax_native
