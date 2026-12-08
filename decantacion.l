%{
#define YYSTYPE char*
#include<string.h>
#include "y.tab.h"
%}

ESTADO "("[0-9]+,[0-9]+")"
TRANSICION [a-z]
%%

					 
{ESTADO}     {yylval=strdup(yytext); return(ESTADO);}
"->"         {return FLECHA;}
{TRANSICION} {yylval = strdup(yytext); return TRANSICION;}
\n           {return SALTO;}
[ \t]+       {}
.            {}

%%

