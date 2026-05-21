%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "libs/ast.h"
#include "libs/table.h"
#include "libs/env.h"

extern int yylex();
extern FILE *yyin;
extern int nb_ligne;
void yyerror(char *s);

void interpreter(AST *node);
int valider_mot(AST *automate, char *mot);
void valider_semantique(char* nom_automate, AST* contenu);
int est_dans_liste(AST* liste, char* val);

AST *racine = NULL; 
%}

%union {
    char *sval;
    struct AST *node;
}

%token AUTOMATE ALPHABET ETATS ETAT_INITIAL FINAUX TRANSITIONS VERIFIER
%token ACCOLADE_GAUCHE ACCOLADE_DROITE VIRGULE POINT_VIRGULE DEUX_POINTS EGALE FLECHE
%token <sval> IDENTIFIANT CHAINE_CARACTERES SYMBOLE
%type <node> programme instruction declaration verification
%type <node> contenu decl_partie liste_identifiants liste_symboles
%type <node> liste_transitions transition
%start programme

%%
programme:
    { $$ = NULL; }
    | programme instruction { 
        if ($1 == NULL) {
            $$ = $2;
            racine = $$;
        } 
        else {
            ajouterSuivant($1,$2);
            $$ = $1;
        }
    }
    ;

instruction:
    declaration { $$ = $1; }
    | verification { $$ = $1; }
    ;

declaration:
    AUTOMATE IDENTIFIANT ACCOLADE_GAUCHE contenu ACCOLADE_DROITE {
        valider_semantique($2, $4);
        $$ = nvNoeud(AST_AUTOMATE,$4,NULL);
        $$->nom = strdup($2);
        env_ajouter_automate($2,$$);
        printf("automate '%s' compile et enregistre avec succes.\n",$2);
    }
    ;

contenu:
    decl_partie { $$ = $1; }
    | contenu decl_partie {
        ajouterSuivant($1,$2);
        $$ = $1;
    }
    ;

decl_partie:
    ALPHABET EGALE ACCOLADE_GAUCHE liste_symboles ACCOLADE_DROITE POINT_VIRGULE {
        $$ = nvNoeud(AST_ALPHABET,$4,NULL);
    }
    | ETATS EGALE ACCOLADE_GAUCHE liste_identifiants ACCOLADE_DROITE POINT_VIRGULE {
        $$ = nvNoeud(AST_ETATS,$4,NULL);
    }
    | ETAT_INITIAL EGALE IDENTIFIANT POINT_VIRGULE {
        AST* id = nvId($3);
        $$ = nvNoeud(AST_ID,id,NULL);
        $$->type = AST_ID;
        AST* e = nvNoeud(AST_PROGRAMME,id,NULL);
        e->type = AST_ID;
        AST* n = nvNoeud(AST_ID,NULL,NULL); 
        n->nom = strdup($3); 
        AST* initN = nvNoeud(AST_ID, NULL, NULL);
        initN->nom = strdup($3);
        $$ = nvNoeud(AST_ID, NULL, NULL); 
        $$->nom = strdup("INITIAL_E");
        $$->gauche = initN; 
    }
    | FINAUX EGALE ACCOLADE_GAUCHE liste_identifiants ACCOLADE_DROITE POINT_VIRGULE {
        $$ = nvNoeud(AST_ID,$4,NULL);
        $$->nom = strdup("FINAUX_E");
    }
    | TRANSITIONS EGALE ACCOLADE_GAUCHE liste_transitions ACCOLADE_DROITE POINT_VIRGULE {
        $$ = nvNoeud(AST_TRANSITIONS,$4,NULL);
    }
    | TRANSITIONS EGALE ACCOLADE_GAUCHE ACCOLADE_DROITE POINT_VIRGULE {
        $$ = nvNoeud(AST_TRANSITIONS,NULL,NULL);
    }
    ;

liste_symboles:
    SYMBOLE { $$ = nvSymb($1); }
    | SYMBOLE VIRGULE liste_symboles {
        AST* s=nvSymb($1);
        s->suivant = $3;
        $$ = s;
    }
    ;

liste_identifiants:
    IDENTIFIANT { $$=nvId($1); }
    | IDENTIFIANT VIRGULE liste_identifiants {
        AST* id=nvId($1);
        id->suivant=$3;
        $$=id;
    }
    ;

liste_transitions:
    transition { $$ = $1; }
    | transition liste_transitions {
        $1->suivant=$2;
        $$=$1;
    }
    ;

transition:
    IDENTIFIANT DEUX_POINTS SYMBOLE FLECHE IDENTIFIANT POINT_VIRGULE {
        AST* a=nvId($1);
        AST* b=nvId($5);
        $$ = nvNoeud(AST_TRANSITIONS,a,b);
        $$->nom = strdup($3);
    }
    ;

verification:
    VERIFIER IDENTIFIANT CHAINE_CARACTERES POINT_VIRGULE {
        AST* id = nvId($2);
        AST* mot = nvNoeud(AST_CHAINE, NULL, NULL);
        mot->nom = strdup($3);
        $$ = nvNoeud(AST_VERIFICATION,id,mot);
    }
    ;
%%
void yyerror(char *s) {
    fprintf(stderr, "erreur syntaxique ligne %d: %s\n", nb_ligne, s);
}

AST* get_partie(AST* contenu,char* marker) {
    AST* c = contenu;
    while (c) {
        if (strcmp(marker,"ALPHABET")==0 && c->type==AST_ALPHABET) 
            return c->gauche;
        if (strcmp(marker,"ETATS")==0 && c->type==AST_ETATS) 
            return c->gauche;
        if (strcmp(marker,"TRANSITIONS")==0 && c->type==AST_TRANSITIONS) 
            return c->gauche;
        if (c->type==AST_ID && c->nom && strcmp(c->nom,marker)==0) 
            return c->gauche;
        c=c->suivant;
    }
    return NULL;
}

int est_dans_liste(AST* liste,char* val) {
    AST* a;
    a=liste;
    while (a) {
        if (a->nom && strcmp(a->nom,val) == 0) 
            return 1;
        a=a->suivant;
    }
    return 0;
}

void valider_semantique(char* nom_automate,AST* contenu) {
    AST* alphabet = get_partie(contenu,"ALPHABET");
    AST* etats = get_partie(contenu,"ETATS");
    AST* initial = get_partie(contenu,"INITIAL_E");
    AST* finaux = get_partie(contenu,"FINAUX_E");
    AST* transitions = get_partie(contenu,"TRANSITIONS");
    // verifier l'etat initial
    if (!initial) fprintf(stderr,"erreur semantique: automate %s sans etat initial\n",nom_automate);
    else if (!est_dans_liste(etats,initial->nom)) {
        fprintf(stderr,"erreur semantique: etat initial '%s' non declare dans les etats\n",initial->nom);
    }
    // verifier les etats finaux
    AST* f = finaux;
    while (f) {
        if (!est_dans_liste(etats, f->nom)) {
            fprintf(stderr,"erreur semantique: etat final '%s' non declare \n",f->nom);
        }
        f=f->suivant;
    }
    // verifier les transitions
    AST* t;
    t=transitions;
    while (t) {
        if (!est_dans_liste(etats,t->gauche->nom)) 
            fprintf(stderr,"erreur semantique: etat source '%s' inconnu dans transition.\n",t->gauche->nom);
        if (!est_dans_liste(etats,t->droite->nom)) 
            fprintf(stderr,"erreur semantique: etat destination '%s' inconnu dans transition.\n",t->droite->nom);
        if (!est_dans_liste(alphabet,t->nom)) 
            fprintf(stderr,"erreur semantique: symbole '%s' inconnu (pas dans l'alphabet).\n",t->nom);
        // verifier si l'automate est deterministe 
        AST* t2=t->suivant;
        while (t2) {
            if (strcmp(t->gauche->nom,t2->gauche->nom)==0 && strcmp(t->nom,t2->nom)==0) {
                fprintf(stderr,"erreur semantique: l'automate est non deterministe! deux transitions depuis '%s' avec '%s'.\n", t->gauche->nom, t->nom);
            }
            t2=t2->suivant;
        }

        t = t->suivant;
    }
}
// interpretation
int valider_mot(AST *automate,char *mot) {
    AST* contenu=automate->gauche;
    AST* initial=get_partie(contenu,"INITIAL_E");
    AST* finaux = get_partie(contenu,"FINAUX_E");
    AST* transitions=get_partie(contenu,"TRANSITIONS");
    char *etat_courant=strdup(initial->nom);
    printf("etat initial : %s\nMot: %s\n",etat_courant, mot);
    int i;
    for (i=0;mot[i]!='\0';i++) {
        char symb[2]={mot[i],'\0'};
        int trouve=0;
        AST* t=transitions;
        while (t) {
            if (strcmp(t->gauche->nom,etat_courant)==0 && strcmp(t->nom,symb)==0) {
                printf("transition: %s --(%s)--> %s\n",etat_courant,symb,t->droite->nom);
                free(etat_courant);
                etat_courant=strdup(t->droite->nom);
                trouve=1;
                break;
            }
            t=t->suivant;
        }
        if (!trouve) {
            printf("aucune transition trouvee pour %s avec %s.\n",etat_courant,symb);
            free(etat_courant);
            return 0;
        }
    }
    // verifier si l'état courant est final
    int accepte=est_dans_liste(finaux,etat_courant);
    free(etat_courant);
    return accepte;
}

void interpreter(AST *node) {
    if (!node) return;
    if (node->type==AST_VERIFICATION) {
        char* nom_auto =node->gauche->nom;
        char* mot=node->droite->nom;
        AST* automate=env_recuperer_automate(nom_auto);
        if (!automate) {
            printf("erreur: automate '%s' introuvable.\n", nom_auto);
        } else {
            int res = valider_mot(automate, mot);
            printf("le mot \"%s\" est : %s par %s\n",mot,res?"ACCEPTE":"REJETE",nom_auto);
        }
    }
    interpreter(node->suivant);
}

int main(int argc,char **argv) {
    if (argc > 1) yyin =fopen(argv[1], "r");
    if (!yyin) {
        perror("Erreur ouverture fichier");
        return 1;
    }
    yyparse();
    if (racine != NULL) {
        printf("\n******************\n");
        interpreter(racine);
        libererAST(racine);
        printf("\n******************\n");
    }
    if (argc > 1) fclose(yyin);
    return 0;
}