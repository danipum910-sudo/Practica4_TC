%{
#define YYSTYPE char*
#define DIM 20 // numero maximo de nodos en el grafo

#include <stdio.h>
#include <string.h>
#include <stdlib.h>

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



//Función auxiliar que concatena cadenas
char* concatenar_con_sep(char *c1, char *separador, char *c2){
	size_t tamaño = strlen(c1) + strlen(separador) + strlen(c2) + 1; 
	/* Calculo tamaño de todo lo que tengo + 1 (carácter terminador) */
	char *resultado = malloc(tamaño); //Reservo tanta memoria como la que necesito
	if (resultado != NULL){
		strcpy(resultado, c1);
		strcat(resultado, separador);
		strcat(resultado, c2);
	}
	else {
		resultado = NULL;
	}
	return resultado;
}
	
%}
%token OP CP TRANSICION NUM COMA SEPARADOR EOL


%%
transicion: /* nada */
	| transicion nodo1 manera nodo2 EOL {add_nodo($2);
					add_nodo($4);
					int i1 = ind_nodo($2);
					int i2 =  ind_nodo($4);
					if (M_ADY[i1][i2] == NULL){
						M_ADY[i1][i2] = $3; 
		/* Mi entrada.txt ya tiene las transiciones
		en ambos sentidos (i1->i2) y (i2->i1), es 
		por ello que yo aqui no hago M_ADY[i2][i1],
		pues ya se establecerá. */
					}
					else {
						char *concatenado = concatenar_con_sep(M_ADY[i1][i2]," + ",$3);
						M_ADY[i1][i2] = concatenado;
						
					}
				}

nodo1: nodo
nodo2: nodo

nodo:	OP NUM COMA NUM CP { char* nodoParcial = concatenar_con_sep($1, $2, $3);
				char * nodo = concatenar_con_sep(nodoParcial,$4,$5);
				free(nodoParcial); //Liberar memoria dinámica
				$$ = nodo;
				
				}
				
manera:	SEPARADOR TRANSICION { $$ = $2; }



%%

int yyerror(char* s) {
	printf("%s\n", s);
	return -1;
}


// devuelve el camino mas corto entre nodoIni y nodoFin segun M_ADY
char* camino(char* nodoIni, char* nodoFin) {
	int i1 = ind_nodo(nodoIni);
	int i2 =  ind_nodo(nodoFin);
	if (i1 != -1 && i2 != -1){
		char *res[DIM][DIM];
		char *pot[DIM][DIM];

		copiar(M_ADY,pot); //Pot = M^1
		int n = 1;
		while (pot[i1][i2] == NULL && n <= DIM){
			iniMatriz(res); //Res debe empezar a NULL
			multiplicar(M_ADY, pot, res); // res = M * pot
			copiar(res,pot); // pot = M^(n+1)
			n++;
		}
		return pot[i1][i2];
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
		char* nodoIni = "(0,0)"; // nodo inicial segun codificacion elegida
	
		//nodo final
		char* nodoFin = "(4,3)"; // nodo final segun codificacion elegida

		// hallar camino mas corto
		char* decants = camino(nodoIni, nodoFin);
		
		printf("Nodo inicial  : %s\n", nodoIni);
		printf("Decantaciones : %s\n", decants);
		printf("Nodo final    : %s\n", nodoFin);
		
	}

	return error;
}

//QUÉ SIGNIFICA CADA TRANSICIÓN

//a: llenarA
//b: llenarB
//c: vaciarA
//d: vaciarB
//e: llenarBdesdeA
//f: llenarAdesdeB
//g: vaciarAenB
//h: vaciarBenA


