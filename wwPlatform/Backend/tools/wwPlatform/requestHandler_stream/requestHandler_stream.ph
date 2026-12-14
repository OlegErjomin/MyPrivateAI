#requires @"tools\wwPlatform\requestHandler_stream\requestHandler_stream.pack"
#include @"pfc\async\executionContext\executionContext.ph"
#include @"pfc\web\http\httpServerApi\request\request.ph"
#include @"pfc\web\http\httpServerApi\requestQueue\requestQueue.ph"
#include @"pfc\core.ph"
#include @"pfc\multiThread\threadpool\threadpool.ph"
#include @"pfc\web\http\httpServerApi\httpserverapi.ph"
#include @"pfc\windowsApi\windowsAPI.ph"

% exported interfaces
#include @"tools\wwPlatform\requestHandler_stream\requestHandler_stream.i"

% exported classes
#include @"tools\wwPlatform\requestHandler_stream\requestHandler_stream.cl"
