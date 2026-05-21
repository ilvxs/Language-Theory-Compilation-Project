#ifndef AST_H
#define AST_H

typedef enum {
    AST_PROGRAMME,
    AST_AUTOMATE,       
    AST_ALPHABET,
    AST_ETATS,
    AST_TRANSITIONS,
    AST_VERIFICATION,   
    AST_ID,
    AST_SYMBOLE,            
    AST_CHAINE          
} ASTType;

typedef struct AST {
    ASTType type;
    char *nom;              
    struct AST *gauche;
    struct AST *droite;
    struct AST *suivant;    
} AST;

AST* nvNoeud(ASTType type, AST* gauche, AST* droite);
AST* nvId(char* nom);
AST* nvSymb(char* nom);
void ajouterSuivant(AST *parent, AST *enfant);
void libererAST(AST* noeud);
#endif