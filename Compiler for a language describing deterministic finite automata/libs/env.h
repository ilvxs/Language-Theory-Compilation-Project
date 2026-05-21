#ifndef ENV_H
#define ENV_H
#include "ast.h"

typedef struct Env {
    char *nom;
    AST *automate_ast; 
    struct Env *suivant;
} Env;

void env_ajouter_automate(char *nom, AST *ast);
AST* env_recuperer_automate(char *nom);

#endif