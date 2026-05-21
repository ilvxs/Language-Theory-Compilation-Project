#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "table.h"

Symbole* symtab = NULL;

Symbole* chercher(char* nom) {
    Symbole* s = symtab;
    while (s) {
        if (strcmp(s->nom, nom) == 0)
            return s;
        s = s->suivant;
    } 
    return NULL;
}

void ajouter(char* nom) {
    if (chercher(nom)) return;
    Symbole* s = (Symbole*)malloc(sizeof(Symbole));
    s->nom = strdup(nom);
    s->type = NULL; 
    s->suivant = symtab;
    symtab = s;
}