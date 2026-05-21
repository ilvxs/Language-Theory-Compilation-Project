#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "ast.h"

AST* nvNoeud(ASTType type, AST* gauche, AST* droite) {
    AST* n = (AST*)malloc(sizeof(AST));
    if (n == NULL) {
        fprintf(stderr, "Erreur d'allocation mémoire\n");
        exit(1);
    }
    n->type = type;
    n->nom = NULL;
    n->gauche = gauche;
    n->droite = droite;
    n->suivant = NULL;
    return n;
}
AST* nvId(char* nom) {
    AST* n = nvNoeud(AST_ID, NULL, NULL);
    n->nom = strdup(nom);
    return n;
}
AST* nvSymb(char* nom) {
    AST* n = nvNoeud(AST_SYMBOLE, NULL, NULL);
    n->nom = strdup(nom);
    return n;
}
void ajouterSuivant(AST *parent, AST *enfant) {
    if (!parent) return;
    AST *temp = parent;
    while (temp->suivant != NULL) {
        temp = temp->suivant;
    }
    temp->suivant = enfant;
}
void libererAST(AST* noeud) {
    if (!noeud) return;
    libererAST(noeud->gauche);
    libererAST(noeud->droite);
    libererAST(noeud->suivant);
    if (noeud->nom) free(noeud->nom);
    free(noeud);
}