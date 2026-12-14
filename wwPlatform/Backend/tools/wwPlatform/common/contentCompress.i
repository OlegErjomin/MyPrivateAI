% Copyright PDC

namespace wwPlatform

monitor interface contentCompress

predicates
    tryCompress : (string SrcRootPath, string SrcFileName, string CompressedFileName [out]) determ.

end interface contentCompress