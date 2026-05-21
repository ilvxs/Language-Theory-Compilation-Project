#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "env.h"

Env *environnement = NULL;

void env_ajouter_automate(char *nom, AST *ast) {
    Env *e = (Env*)malloc(sizeof(Env));
    e->nom = strdup(nom);
    e->automate_ast = ast;
    e->suivant = environnement;
    environnement = e;
}

AST* env_recuperer_automate(char *nom) {
    Env *cur = environnement;
    while (cur) {
        if (strcmp(cur->nom, nom) == 0) {
            return cur->automate_ast;
        }
        cur = cur->suivant;
    }
    return NULL;
}