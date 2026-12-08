#include <vector>
#include <array>
#include <iostream>

constexpr int max[2] = {7,3};
unsigned  contador = 1;


struct estado{

  std::array<int,2> vasija;

};



void printear(std::string cod, const std::array<int, 2> &vasija1, const std::array<int, 2> &vasija2  ){

  std::cout <<"(" << vasija1[0] << "," << vasija1[1] << ")->" << cod <<"(" << vasija2[0] << "," << vasija2[1] << ")\n" ;

}


bool v(const std::array<int, 2> &vasija, const std::vector<std::array<int,2>> &pendientes){

  
  size_t i = 0, tamanyo = pendientes.size();
  bool yaEsta = false;
  while(!yaEsta && i < tamanyo){

      
    if(pendientes[i] == vasija){
       
      yaEsta = true; 
    }
    i++;
  }
    return yaEsta;    
}


void llenar(std::array<int, 2> vasija, std::vector<std::array<int,2>> &pendientes, int i, int j, bool recorrer){

 
  std::array<int, 2> aux = vasija;
  vasija[j] = vasija[j] - (max[i] - vasija[i]);
  vasija[i] = max[i] ;
  std::string s = (i % 2 == 0)? "e" : "f";
  if(recorrer) printear(s, aux, vasija);   //std::cout << s <<" "  <<"Llenar(" << i << ", " << j << "): "  << vasija[0] << " " << vasija[1] << "\n"
  bool yaEsta = v(vasija, pendientes);  
  if(!yaEsta){
    
    std::cout <<"Llenar(" << i << ", " << j << "): " << vasija[0] << " " << vasija[1] << "\n";
    pendientes.push_back(vasija);
    contador++;
  }
}

void llenar(std::array<int, 2> vasija, std::vector<std::array<int,2>> &pendientes,  int i, bool recorrer){

  std::array<int, 2> aux = vasija;
  vasija[i]= max[i];
  bool yaEsta = v(vasija, pendientes);
  std::string s = (i % 2 == 0)? "a" : "b";
  if(recorrer) printear(s, aux, vasija); //std::cout << s << " " <<"Llenar(" << i << ", Grifo): "  << vasija[0] << " " << vasija[1] << "\n";  
  if(!yaEsta){
   
    std::cout <<"Llenar(" << i << ", Grifo): " << vasija[0] << " " << vasija[1] << "\n";
    pendientes.push_back(vasija);
    contador++;
  } 
}

void vaciar(std::array<int, 2> vasija,  std::vector<std::array<int,2>> &pendientes,int i, int j, bool recorrer){

  std::array<int, 2> aux = vasija;
  vasija[j] = vasija[i] + vasija[j];
  vasija[i] = 0 ;
  std::string s = (i % 2 == 0)? "h" : "g";
  if(recorrer) printear(s, aux, vasija);//std::cout << s << " " <<"Vaciar(" << i << ", " << j << "): " << vasija[0] << " " << vasija[1] << "\n";  
  bool yaEsta = v(vasija, pendientes);  
  if(!yaEsta){
    
    std::cout <<"Vaciar(" << i << ", " << j << "): " << vasija[0] << " " << vasija[1] << "\n"; 
    pendientes.push_back(vasija);
    contador++;
  }
}

void vaciar(std::array<int, 2> vasija, std::vector<std::array<int,2>> &pendientes, int i, bool recorrer){

  auto vasija_vieja = vasija;
  vasija[i]= 0;
  bool yaEsta = v(vasija, pendientes);
  std::string s = (i % 2 == 0)? "c" : "d";
  if(recorrer) printear(s, vasija_vieja, vasija); //std::cout << s <<" " <<"Vaciar(" << i << ", Desague): " << vasija[0] << " " << vasija[1] << "\n";  
  if(!yaEsta){
    
    std::cout <<"Vaciar(" << i << ", Desague): " << vasija[0] << " " << vasija[1] << "\n";
    contador ++;
    pendientes.push_back(vasija);
  }
}

void iterar(std::vector<std::array<int,2>> &estados, bool recorrer ){


  for(size_t i = 0 ; i < estados.size() ; i++){

    auto p = estados[i];

    for( int k = 0; k < 2 ; k++){

      int j = ( k + 1)%2;
      if(p[k] != 0) vaciar(p, estados, k, recorrer );
      if(p[k] != max[k]) llenar(p,estados, k, recorrer);
      if( max[k] - p[k] <= p[j] &&  max[k] - p[k] > 0 ) llenar(p, estados, k, j, recorrer);
      if(p[k] <= max[j] - p[j] && p[k] > 0) vaciar(p, estados, k, j, recorrer) ; 
    } 
    
  }

}

int main(){

  std::array<int, 2> p{{}};
  std::vector<std::array<int, 2>> estados;
  estados.reserve(32);
  estados.push_back(p);
  std::cout <<"Inicial: " << p[0] << " " << p[1] << "\n";

  iterar(estados, false);  
  std::cout << "\n -------------- \n"; 
  iterar(estados, true);

  estados.clear();
  estados.shrink_to_fit();
  std::cout << contador << "\n";
  return 0;


}
