#requires @"main.pack"
% publicly used packages
#include @"pfc\core.ph"
#include @"pfc\exception\exception.ph"
#include @"pfc\web\json\json.ph"
#include @"pfc\web\json\jsonRpc\jsonRpc.ph"
#include @"pfc\web\json\jsonRpcApi\jsonRpcApi.ph"
#include @"pfc\com\com.ph"
#include @"pfc\com\comSupport\comSupport.ph"

% exported interfaces
#include @"mcpSession.i"
% exported classes
#include @"mcpSession.cl"
#include @"main.cl"
#include @"onecQuery.cl"
#include @"onecConnection.cl"
#include @"onecExec.cl"
#include @"mcpTools.cl"
