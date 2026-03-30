%{
    #include "y.tab.h"
    int countn=0;
%}
%option yylineno

alpha [a-zA-Z\x80-\xFF]
digit [0-9]
unary "++"|"--"

%%

"பதிப்பி"                    { strcpy(yylval.nd_obj.name,(yytext)); return PRINTFF; }
"உள்ளீடு"                    { strcpy(yylval.nd_obj.name,(yytext)); return SCANFF; }
"முழுஎண்"                    { strcpy(yylval.nd_obj.name,(yytext)); return INT; }
"தசமஎண்"                    { strcpy(yylval.nd_obj.name,(yytext)); return FLOAT; }
"எழுத்து"                    { strcpy(yylval.nd_obj.name,(yytext)); return CHAR; }
"வெறுமை"                    { strcpy(yylval.nd_obj.name,(yytext)); return VOID; }
"திரும்பு"                   { strcpy(yylval.nd_obj.name,(yytext)); return RETURN; }
"சுழல்"                      { strcpy(yylval.nd_obj.name,(yytext)); return FOR; }
"என்றால்"                    { strcpy(yylval.nd_obj.name,(yytext)); return IF; }
"இல்லையென்றால்"              { strcpy(yylval.nd_obj.name,(yytext)); return ELSE; }
^"#include"[ ]*<.+\.h>      { strcpy(yylval.nd_obj.name,(yytext)); return INCLUDE; }
"உண்மை"                      { strcpy(yylval.nd_obj.name,(yytext)); return TRUE; }
"பொய்"                       { strcpy(yylval.nd_obj.name,(yytext)); return FALSE; }
[-]?{digit}+                { strcpy(yylval.nd_obj.name,(yytext)); return NUMBER; }
[-]?{digit}+\.{digit}{1,6}  { strcpy(yylval.nd_obj.name,(yytext)); return FLOAT_NUM; }
{alpha}({alpha}|{digit})* { strcpy(yylval.nd_obj.name,(yytext)); return ID; }
{unary}                     { strcpy(yylval.nd_obj.name,(yytext)); return UNARY; }
"<="                        { strcpy(yylval.nd_obj.name,(yytext)); return LE; }
">="                        { strcpy(yylval.nd_obj.name,(yytext)); return GE; }
"=="                        { strcpy(yylval.nd_obj.name,(yytext)); return EQ; }
"!="                        { strcpy(yylval.nd_obj.name,(yytext)); return NE; }
">"                         { strcpy(yylval.nd_obj.name,(yytext)); return GT; }
"<"                         { strcpy(yylval.nd_obj.name,(yytext)); return LT; }
"&&"                        { strcpy(yylval.nd_obj.name,(yytext)); return AND; }
"||"                        { strcpy(yylval.nd_obj.name,(yytext)); return OR; }
"+"                         { strcpy(yylval.nd_obj.name,(yytext)); return ADD; }
"-"                         { strcpy(yylval.nd_obj.name,(yytext)); return SUBTRACT; }
"/"                         { strcpy(yylval.nd_obj.name,(yytext)); return DIVIDE; }
"*"                         { strcpy(yylval.nd_obj.name,(yytext)); return MULTIPLY; }
\/\/.* { ; }
\/\*(.*\n)*.*\*\/           { ; } 
[ \t\r]* { ; }
[\n]                        { countn++; }
.                           { return *yytext; }
["].*["]                    { strcpy(yylval.nd_obj.name,(yytext)); return STR; }
['].[']                     { strcpy(yylval.nd_obj.name,(yytext)); return CHARACTER; }

%%

int yywrap() {
    return 1;
}