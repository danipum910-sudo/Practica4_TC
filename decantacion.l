%{
#define YYSTYPE char*
#include<string.h>
#include "y.tab.h"
%}

ESTADO "["[0-9]+,[0-9]+"]"
TRANSICION [a-h]
ID [a-zA-Z_][a-zA-Z0-9_]*      

%%

"graph"      { return GRAFO; }					 
{ESTADO}     {yylval=strdup(yytext); return(ESTADO); }
"->"         {return FLECHA;}
 
{TRANSICION} {yylval = strdup(yytext); return TRANSICION;}
{ID}         { yylval = strdup(yytext); return ID; }

[(]       {return OP;}
[)]          {return CP;}
[{]          {return OB;}
[}]          {return CB;}
[;]          {return SC;}
[ \t\r\n]+   {}
.            {}

%%

