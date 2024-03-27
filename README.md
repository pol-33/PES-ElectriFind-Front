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

## To Run the App: (Desde Visual Studio Code)
Per a poder testejar i utilitzar la app, és necessari configurar el fitxer .env amb les API keys corresponents. 
1. Per a fer-ho, cal copiar el fitxer 'template.env' de la arrel del projecte. 
2. A la còpia se li ha de posar el nom '.env', per tal que seguint les regles del gitignore no es pugi al repositori de GitHub (per seguretat NO s'han de pujar les API keys pròpies). 
3. Omplir el fitxer amb les API keys corresponents
4. Selecciona el dispositiu simulador a VSCode (de moment només funciona amb Android)
5. Des del terminar fer 'flutter run' o bé des del menú run prémer a run without debugging

## Installation: (Desde Visual Studio Code)
Instal·lem el IDE des del que vulguem treballar en el nostre cas [VS Code](https://code.visualstudio.com/download), haurem d'instal·lar [Docker](https://www.docker.com/get-started/) també.
Per fer servir [Flutter](https://docs.flutter.dev/release/archive?tab=windows), podrem descarregar el seu SDK des de la pàgina web o des de l'extensió de Visual Studio, una vegada descarregada en qualsevol dels dos llocs, haurem d'editar les variables d'entorn per afegir una línia més dintre del path perquè reconegui la carpeta "bin" dintre de la carpeta del SDK de Flutter que haurem descarregar, en alguns casos el Visual Studio ho fa automàtic a través de l'extensió.
He seguit el següent [tutorial](https://blog.logrocket.com/containerizing-flutter-web-apps-with-docker/).

I per executar la app desde Docker (de moment només a web) executarem les seguents comandes a la terminal local, dintre del directori del projecte: 
 - docker build . -t flutter_docker
 - docker run -i -p 8080:5000 -td flutter_docker
 
## Obtenir API Key Google Maps: (Desde Google Cloud)
1. Registrar-se a [Google Cloud Console](https://console.cloud.google.com/) (cal introduir una targeta bancaria)
2. Seleccionar NEW PROJECT i omplir els detalls
3. Anar a la secció LIBRARY de la barra lateral (o buscar-la mitjançant el cercador)
4. Buscar Maps SDK
5. Seleccionar Maps SDK for iOS i prémer habilitar
6. Seleccionar Maps SDK for Android i prémer habilitar
7. Fer click al menú credencials de la barra lateral
8. Prémer a crear credencials -> API Key
9. Entrar dins la API i definir les resticcions de API i seleccionar les APIs que utilitzarem amb la API Key concreta

## Change the default branch from main to development
En cas que es en fer git pull i push es vulgui canviar la branca per defecte de main a development, per motius de comoditat, cal executar els següents passos:
git config --global init.defaultBranch {branchName}