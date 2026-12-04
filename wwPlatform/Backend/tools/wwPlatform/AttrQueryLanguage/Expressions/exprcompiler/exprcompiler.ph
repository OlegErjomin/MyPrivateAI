#requires @"tools\wwPlatform\AttrQueryLanguage\Expressions\exprcompiler\exprcompiler.pack"

% publicly used packages
#include @"pfc\odbc\Odbc.ph"
#include @"pfc\stream\stream.ph"
#include @"pfc\string\string.ph"
#include @"pfc\syntax\syntax.ph"
#include @"pfc\web\json\json.ph"
#include @"tools\wwPlatform\AttrQueryLanguage\AttrQueryService.ph"
#include @"tools\wwPlatform\dbmanagement\dbmanagement.ph"

% exported interfaces
#include @"tools\wwPlatform\AttrQueryLanguage\Expressions\exprcompiler\exprcompiler.i"

% exported classes
#include @"tools\wwPlatform\AttrQueryLanguage\Expressions\exprcompiler\exprcompiler.cl"
#include @"tools\wwPlatform\AttrQueryLanguage\Expressions\exprcompiler\exprHelp.cl"
#include @"tools\wwPlatform\AttrQueryLanguage\Expressions\exprcompiler\exprRepository.cl"


