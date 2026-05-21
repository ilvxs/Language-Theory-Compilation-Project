#ifndef TABLE_H
#define TABLE_H

typedef struct Symbole {
    char* nom;
    char* type; 
    struct Symbole* suivant;
} Symbole;

Symbole* chercher(char* nom) ;
void ajouter(char* nom); 
#endif