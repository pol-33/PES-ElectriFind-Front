# ElectriFind

## Integrants:
- andreu.martin 
- alvar.dalda 
- ona.vera 
- sergi.navarra 
- pol.plana 
- laia.ferrer.moser 
- salvador.moya 
- anna.melkumyan

## Installation: (Desde Visual Studio Code)
Instal·lem el IDE des del que vulguem treballar en el nostre cas [VS Code](https://code.visualstudio.com/download), haurem d'instal·lar [Docker](https://www.docker.com/get-started/) també.
Per fer servir [Flutter](https://docs.flutter.dev/release/archive?tab=windows), podrem descarregar el seu SDK des de la pàgina web o des de l'extensió de Visual Studio, una vegada descarregada en qualsevol dels dos llocs, haurem d'editar les variables d'entorn per afegir una línia més dintre del path perquè reconegui la carpeta "bin" dintre de la carpeta del SDK de Flutter que haurem descarregar, en alguns casos el Visual Studio ho fa automàtic a través de l'extensió.
He seguit el següent [tutorial](https://blog.logrocket.com/containerizing-flutter-web-apps-with-docker/).

I per executar la app desde Docker (de moment només a web) executarem les seguents comandes a la terminal local, dintre del directori del projecte: 
 - docker build . -t flutter_docker
 - docker run -i -p 8080:5000 -td flutter_docker