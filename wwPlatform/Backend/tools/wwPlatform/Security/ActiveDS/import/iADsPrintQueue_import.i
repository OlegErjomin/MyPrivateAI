/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsPrintQueue_import supports iADs_import

properties
    printerPath : string.

properties
    model : string.

properties
    datatype : string.

properties
    printProcessor : string.

properties
    description : string.

properties
    location : string.

properties
    startTime : comDomains::oleDate.

properties
    untilTime : comDomains::oleDate.

properties
    defaultJobPriority : integer.

properties
    priority : integer.

properties
    bannerPage : string.

properties
    printDevices : comDomains::variant.

properties
    netAddresses : comDomains::variant.

predicates
    iADsPrintQueue_native : () -> iADsPrintQueue_native Native.

end interface iADsPrintQueue_import
