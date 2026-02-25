%{
#include <string.h>
#include "util.h"
#include "tokens.h"
#include "errormsg.h"

int charPos=1;

int yywrap(void)
{
 charPos=1;
 return 1;
}


void adjust(void)
{
 EM_tokPos=charPos;
 charPos+=yyleng;
}

static int comment_depth = 0;
static char string_buf[4096];
static int string_len;

%}

%x COMMENT
%x STR

%%

 /* Whitespace */
[ \t\r\f]+    {adjust(); continue;}
\n            {adjust(); EM_newline(); continue;}

 /* Nested comments */
"/*"          {adjust(); comment_depth = 1; BEGIN(COMMENT);}
<COMMENT>"/*" {charPos += yyleng; comment_depth++;}
<COMMENT>"*/" {charPos += yyleng; if (--comment_depth == 0) BEGIN(INITIAL);}
<COMMENT>\n   {EM_tokPos = charPos; charPos++; EM_newline();}
<COMMENT>.    {charPos += yyleng;}
<COMMENT><<EOF>> {EM_error(EM_tokPos, "unterminated comment"); return 0;}

 /* String literals */
\"            {adjust(); string_len = 0; BEGIN(STR);}
<STR>\"       {charPos++; string_buf[string_len] = '\0'; yylval.sval = String(string_buf); BEGIN(INITIAL); return STRING;}
<STR>\\n      {charPos += yyleng; if (string_len < 4095) string_buf[string_len++] = '\n';}
<STR>\\t      {charPos += yyleng; if (string_len < 4095) string_buf[string_len++] = '\t';}
<STR>\\\"     {charPos += yyleng; if (string_len < 4095) string_buf[string_len++] = '"';}
<STR>\\\\     {charPos += yyleng; if (string_len < 4095) string_buf[string_len++] = '\\';}
<STR>\\^[@A-Z\[\\\]^_] {
                charPos += yyleng;
                if (string_len < 4095) string_buf[string_len++] = yytext[2] - '@';
              }
<STR>\\[0-9][0-9][0-9] {
                charPos += yyleng;
                if (string_len < 4095) string_buf[string_len++] = (char)atoi(yytext + 1);
              }
<STR>\\[ \t\r\f\n]+\\ {
                /* multiline string continuation: ignore whitespace between backslashes */
                int i;
                for (i = 0; i < yyleng; i++) {
                  if (yytext[i] == '\n') {
                    EM_tokPos = charPos;
                    charPos++;
                    EM_newline();
                  } else {
                    charPos++;
                  }
                }
              }
<STR>\\.      {charPos += yyleng; EM_error(EM_tokPos, "illegal escape sequence");}
<STR>\n       {EM_error(EM_tokPos, "unterminated string"); EM_tokPos = charPos; charPos++; EM_newline(); BEGIN(INITIAL);}
<STR>.        {charPos += yyleng; if (string_len < 4095) string_buf[string_len++] = yytext[0];}
<STR><<EOF>>  {EM_error(EM_tokPos, "unterminated string"); return 0;}

 /* Keywords - must precede identifier rule */
array         {adjust(); return ARRAY;}
break         {adjust(); return BREAK;}
do            {adjust(); return DO;}
else          {adjust(); return ELSE;}
end           {adjust(); return END;}
for           {adjust(); return FOR;}
function      {adjust(); return FUNCTION;}
if            {adjust(); return IF;}
in            {adjust(); return IN;}
let           {adjust(); return LET;}
nil           {adjust(); return NIL;}
of            {adjust(); return OF;}
then          {adjust(); return THEN;}
to            {adjust(); return TO;}
type          {adjust(); return TYPE;}
var           {adjust(); return VAR;}
while         {adjust(); return WHILE;}

 /* Identifiers */
[a-zA-Z][a-zA-Z0-9_]*  {adjust(); yylval.sval = String(yytext); return ID;}

 /* Integer constants */
[0-9]+        {adjust(); yylval.ival = atoi(yytext); return INT;}

 /* Punctuation - multi-char tokens first */
":="          {adjust(); return ASSIGN;}
"<>"          {adjust(); return NEQ;}
"<="          {adjust(); return LE;}
">="          {adjust(); return GE;}
","           {adjust(); return COMMA;}
":"           {adjust(); return COLON;}
";"           {adjust(); return SEMICOLON;}
"("           {adjust(); return LPAREN;}
")"           {adjust(); return RPAREN;}
"["           {adjust(); return LBRACK;}
"]"           {adjust(); return RBRACK;}
"{"           {adjust(); return LBRACE;}
"}"           {adjust(); return RBRACE;}
"."           {adjust(); return DOT;}
"+"           {adjust(); return PLUS;}
"-"           {adjust(); return MINUS;}
"*"           {adjust(); return TIMES;}
"/"           {adjust(); return DIVIDE;}
"="           {adjust(); return EQ;}
"<"           {adjust(); return LT;}
">"           {adjust(); return GT;}
"&"           {adjust(); return AND;}
"|"           {adjust(); return OR;}

 /* Illegal tokens */
.             {adjust(); EM_error(EM_tokPos, "illegal token");}

%%
