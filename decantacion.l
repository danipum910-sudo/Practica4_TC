%{
#define YYSTYPE char*
#include<string.h>
#include "y.tab.h"
#include <stdio.h>
%}


%%
"("	{yylval = strdup(yytext);  return(OP); }
")"	{yylval = strdup(yytext); return(CP); }
[a-h]	{yylval = strdup(yytext); return(TRANSICION);}
[0-9]+	{yylval = strdup(yytext); return(NUM);} //El yylval convierte lo que va a devolver 
","	{yylval = strdup(yytext); return(COMA);}
"->"	{return(SEPARADOR); }
\n	{return(EOL);}
.	{return(yytext[0]);} /* Caracter inesperado */

%%
	
