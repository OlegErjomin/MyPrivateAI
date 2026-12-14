/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsFileService_import supports iADsService_import

properties
    description : string.

properties
    maxUserCount : integer.

predicates
    iADsFileService_native : () -> iADsFileService_native Native.

end interface iADsFileService_import
