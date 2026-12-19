%{
#define YYSTYPE char*
#define DIM 100 // numero maximo de nodos en el grafo

#include <stdio.h>
#include <string.h>
#include <stdlib.h>

int yylex(void);              
int yyerror(const char*);
int origen;

// estructura con el conjunto de los ids de nodos
// no es obligatorio utilizarla, pero conveniente
struct NodoDict {
	char* nodos[DIM];
	int total;
} NODO_DICT;

// operacion para NODO_DICT
// devuelve el indice dentro de NODO_DICT de nodo. Si no esta, -1
int ind_nodo(char* nodo) {
	int ind = -1;
	for (int i = 0; i < NODO_DICT.total && ind==-1; i++) {
		if (strcmp(nodo, NODO_DICT.nodos[i]) == 0) {
			ind = i;
		}
	}
	return ind;
}

// operacion para NODO_DICT
// guardar un id de nodo en NODO_DICT
void add_nodo(char* nodo) {
	// si nodo no pertence a NODO_DICT, incluirlo
	if (ind_nodo(nodo) == -1 && NODO_DICT.total < DIM) {
		NODO_DICT.nodos[NODO_DICT.total] = nodo;
		NODO_DICT.total++;
	}
}
	
// forma simple de definir la matriz de adyacencia mediante una matriz de cadenas 
// muy conveniente para representar la matriz de adyacencia
// (aunque se puede optar por otras alternativas, no es aconsejable)

// matriz de adyacencia
char* M_ADY[DIM][DIM];

//inicializa una matriz cuadrada DIM x DIM con punteros nulos
void iniMatriz(char* matriz[DIM][DIM]) {
	for (int i = 0; i < DIM; i++) {
		for (int j = 0; j < DIM; j++) {
			matriz[i][j] = NULL;
		}
	}
}

char* concatenar_con_sep(char *c1, char *sep, char *c2){
  
  if (c1 == NULL || sep == NULL || c2 == NULL) return NULL;

	size_t tam = strlen(c1) + strlen(sep) + strlen(c2) + 1;
	char* resultado = malloc(tam);
	if (resultado != NULL) {
		strcpy(resultado, c1);
		strcat(resultado, sep);
		strcat(resultado, c2);
	}
	return resultado;

}

/*
 * Calcula la multiplicacion simbolica de matrices 
 * cuadradas DIM x DIM: res = t1*t2
 *
 * CUIDADO: res DEBE SER UNA MATRIZ DISTINTA A t1 y t2
 * Por ejemplo, NO SE DEBE USAR en la forma:
 *           multiplicar(pot, t, pot); //MAL
 */
void multiplicar(char* t1[DIM][DIM], char* t2[DIM][DIM], char* res[DIM][DIM]) {
	char* sepm = " + "; char* sepc = " ";
	for (int i = 0; i < DIM; i++) {
		for (int j = 0; j < DIM; j++) {
			for (int k = 0; k < DIM; k++) {
				if (t1[i][k]!=NULL && t2[k][j]!= NULL) {
					int len1 = strlen(t1[i][k]); 
					int len2 = strlen(t2[k][j]);
					int lenres = res[i][j]!=NULL?strlen(res[i][j]):0;
					int lensepm = res[i][j]!=NULL?strlen(sepm):0;
					int lensepc = strlen(sepc);
					
					char* aux = res[i][j];
					res[i][j] = (char*) calloc(lenres + lensepm + len1 + lensepc + len2 + 1, sizeof(char));
					if (aux != NULL) {
						strcpy(res[i][j], aux);
						strcat(res[i][j], sepm);
					}

					strcat(res[i][j],t1[i][k]);
					strcat(res[i][j],sepc);
					strcat(res[i][j],t2[k][j]);
					free(aux);
				}
			}
		}
	}
}

// copia no profuda de una matriz orig en la matriz copia
void copiar(char* orig[DIM][DIM], char* copia[DIM][DIM]) {
	for (int i = 0; i < DIM; i++) {
		for (int j = 0; j < DIM; j++) {
				copia[i][j] = orig[i][j];
		}
	}
}

%}

%token ESTADO FLECHA TRANSICION GRAFO ID OP CP OB CB SC

%%

fich : lista    
  | GRAFO ID OB lista CB
  ;
lista :
  | lista transicion
  ;
transicion : ESTADO FLECHA ESTADO OP TRANSICION CP SC { int i = ind_nodo($1), j = ind_nodo($3);
                                                      if(i == -1){add_nodo($1); i = ind_nodo($1);}
                                                      if (j == -1){ add_nodo($3); j = ind_nodo($3);} 
                                                      if (M_ADY[i][j] == NULL) M_ADY[i][j] = $5;
                                                      else {M_ADY[i][j] = concatenar_con_sep(M_ADY[i][j], " + ", $5);}}
  ;
  

%%

int yyerror(const char* s) {
	printf("%s\n", s);
	return -1;
}


// devuelve el camino mas corto entre nodoIni y nodoFin segun M_ADY
char* camino(char* nodoIni, char* nodoFin) {
  int ini = ind_nodo(nodoIni);
  int fin = ind_nodo(nodoFin);
  if(ini == -1 || fin == -1) return NULL;
  if(ini == fin) return strdup("");
 
  char *actual[DIM][DIM];
  char *siguiente[DIM][DIM];
  iniMatriz(actual);

  copiar(M_ADY,actual);
  for (int k = 1; k <= NODO_DICT.total; k++) {

      if (actual[ini][fin] != NULL) {
          return actual[ini][fin];   
      }

      iniMatriz(siguiente);                 
      multiplicar(actual, M_ADY, siguiente);

      copiar(siguiente, actual);
    }

    return NULL;		
}

int main() {

	//inicializar conjunto nodo->indice (si se necesitase)
	NODO_DICT.total = 0;

	//inicializar matriz de adyacencia
	iniMatriz(M_ADY);

	
	// parsear la entrada para rellenar la matriz de adyacencia M_ADY 
	// y, si se necesita, el conjunto de nodos NODO_DICT
	int error = yyparse();

	if (error == 0) {
		// usando la matriz de adyacencia M_ADY,
		// encontrar el camino mas corto entre nodo inicial y final

		//nodo inicial
		char* nodoIni = "[0,0]"; // nodo inicial segun codificacion elegida
	
		//nodo final
		char* nodoFin = "[0,5]"; // nodo final segun codificacion elegida

		// hallar camino mas corto
		char* decants = camino(nodoIni, nodoFin);
		
		printf("Nodo inicial  : %s\n", nodoIni);
    if(decants == NULL) printf("No hay camino \n");
		else{printf("Decantaciones : %s\n", decants);}
		printf("Nodo final    : %s\n", nodoFin);
		
	}

	return error;
}
