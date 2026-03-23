%{
#include "y.tab.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
%}

%option noyywrap

%%

[ \t\r\n]+              ; /* FIX: Added \r to strictly ignore Windows line endings! */

"முழுஎண்"               { return INT_TYPE; }
"தசமஎண்"               { return FLOAT_TYPE; }
"சரம்"                 { return STRING_TYPE; }
"என்றால்"               { return IF; }
"இல்லையென்றால்"         { return ELSE; }
"வரை"                  { return WHILE; }
"பதிப்பி"                 { return PRINT; }

[a-zA-Z_A-Za-z0-9\x80-\xFF]+ { 
    yylval.str = strdup(yytext); 
    return ID; 
}

[0-9]+ { 
    yylval.val = atof(yytext); 
    return INT_LIT; 
}

[0-9]+\.[0-9]{1,2} { 
    yylval.val = atof(yytext); 
    return FLOAT_LIT; 
}

\"[^\"]*\" { 
    yylval.str = strdup(yytext); 
    return STRING_LIT; 
}

"=="                    { return EQ; }
"!="                    { return NEQ; }
"<="                    { return LE; }
">="                    { return GE; }
"<"                     { return LT; }
">"                     { return GT; }

"+"                     { return ADD; }
"-"                     { return SUB; }
"*"                     { return MUL; }
"/"                     { return DIV; }
"="                     { return ASSIGN; }

[(){};]                 { return yytext[0]; }

.                       { printf("Lexical Error (சொற்பிழை): '%s'\n", yytext); }

%%