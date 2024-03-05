## ElectriFind

#Integrants:
- andreu.martin 
- alvar.dalda 
- ona.vera 
- sergi.navarra 
- pol.plana 
- laia.ferrer.moser 
- salvador.moya 
- anna.melkumyan

#Installation: (Desde Visual Studio Code)
Instalem el IDE desde el que volguem treballar en el nostre cas [VS Code](https://code.visualstudio.com/download), haurem d'instalar [Docker](https://www.docker.com/get-started/) també.
Per fer servir [Flutter](https://docs.flutter.dev/release/archive?tab=windows), podrem descargar el seu SDK desde la pagina web o desde la extensió de Visual Studio, una vegada descargada en cualsevol del dos llocs, haurem de editar les variables d'entorn per afegir una linea mes dintre del path per a que reconeixi la carpeta "bin" dintre de la carpeta del SDK de Flutter que haurem descargar, en alguns casos el Visual Studio ho fa automatic a traves de la extensió.
He seguit el seguent [tutorial](https://blog.logrocket.com/containerizing-flutter-web-apps-with-docker/).

I per executar la app desde Docker (de moment només a web) executarem les seguents comandes a la terminal local, dintre del directori del projecte: 
    docker build . -t flutter_docker
    docker run -i -p 8080:5000 -td flutter_docker