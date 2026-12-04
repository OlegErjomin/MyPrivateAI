/********************************************************************************
                    Copyright PDC
********************************************************************************/

namespace wwPlatform

interface iADsComputer_import supports iADs_import

properties
    computerID : string (o).

properties
    site : string (o).

properties
    description : string.

properties
    location : string.

properties
    primaryUser : string.

properties
    owner : string.

properties
    division : string.

properties
    department : string.

properties
    role : string.

properties
    operatingSystem : string.

properties
    operatingSystemVersion : string.

properties
    model : string.

properties
    processor : string.

properties
    processorCount : string.

properties
    memorySize : string.

properties
    storageCapacity : string.

properties
    netAddresses : comDomains::variant.

predicates
    iADsComputer_native : () -> iADsComputer_native Native.

end interface iADsComputer_import
