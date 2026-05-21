%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "libs/ast.h"
#include "parser.tab.h" 
int nb_ligne = 1;
%}
Alpha        [a-z]
Nbr          [0-9]
Id           [A-Z]({Alpha}|{Nbr})*
Espace       [ \r\t]+
SautLigne    \n
Commentaire  #.*
Chaine       \"[^\"]*\"
%%

"automate"      { return AUTOMATE; }
"alphabet"      { return ALPHABET; }
"etats"         { return ETATS; }
"initial"       { return ETAT_INITIAL; }
"finaux"        { return FINAUX; }
"transitions"   { return TRANSITIONS; }
"verifier"      { return VERIFIER; }

{Id}            { yylval.sval = strdup(yytext); return IDENTIFIANT;}
{Alpha}|{Nbr}   { yylval.sval = strdup(yytext); return SYMBOLE; }
{Chaine}        { // On retire les guillemets pour stocker le mot pur
                  int len = strlen(yytext) - 2;
                  yylval.sval = malloc(len + 1);
                  strncpy(yylval.sval, yytext + 1, len);
                  yylval.sval[len] = '\0';
                  return CHAINE_CARACTERES;}

"{"             { return ACCOLADE_GAUCHE; } 
"}"             { return ACCOLADE_DROITE; }
","             { return VIRGULE; }
";"             { return POINT_VIRGULE; }
":"             { return DEUX_POINTS; }
"="             { return EGALE; }
"->"            { return FLECHE; }

{Commentaire}   {/* Ignorer */}
{Espace}        {/* Ignorer */}
{SautLigne}     {nb_ligne++; }
.               { printf("Erreur lexicale : %s\n", yytext); }
%%
int yywrap() {
    return 1;
}