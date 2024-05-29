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


# iOS Emulator

## Ruby Installation:
Per a poder executar l'emulador d'iOS, cal tenir instal·lat XCode i tenir instal·lat Ruby. Per a instal·lar Ruby, cal executar la següent comanda:
https://mac.install.guide/ruby/13

1. Install Ruby
brew install ruby

2. Add Ruby to your PATH
open -e ~/.zshrc

On Apple silicon, add this at the end of your ~/.zshrc or ~/.zprofile file:

if [ -d "/opt/homebrew/opt/ruby/bin" ]; then
  export PATH=/opt/homebrew/opt/ruby/bin:$PATH
  export PATH=`gem environment gemdir`/bin:$PATH
fi

On Mac Intel, add this at the end of your ~/.zshrc or ~/.zprofile file.

if [ -d "/usr/local/opt/ruby/bin" ]; then
  export PATH=/usr/local/opt/ruby/bin:$PATH
  export PATH=`gem environment gemdir`/bin:$PATH
fi

3. Reload your shell
source ~/.zshrc (or source ~/.zprofile)

4. Confirm that Ruby is installed
ruby -v

5. Install CocoaPods
sudo gem install cocoapods -V

## iOS Emulator Installation:
If you are working with a local server, you have to edit the BaseService accordingly. 

For android, the url should be set to:
String _baseUrl = 'http://10.0.2.2:8080/api';

While for iOS it should look like:
String _baseUrl = 'http://localhost:8080/api';

To open an iPhoen simulator you should run the command:
https://medium.com/front-end-weekly/how-to-create-your-first-ios-flutter-app-on-macos-7dfa9c3e1962
https://medium.com/@developer.faysalhasan/setting-up-a-professional-flutter-environment-for-ios-app-development-4cec192e2235

open -a Simulator


## Google Maps API Key on iOS:
To use Google Maps on iOS, you need to set the API key following the steps below:

1. Go to the Google Cloud Platform Console and get your API key (Remember to activate Maps SDK for iOS).
2. Copy the file named Keys_template.plist from the ios folder and paste it in the same folder with the name Keys.plist
3. Open the Keys.plist file and replace the value of the GoogleMapsApiKey key with your API key.
4. Open Xcode with the command "open ios/Runner.xcworkspace"
5. In Xcode, select the Runner project in the left sidebar, left-click on the Runner and add the Keys.plist file to Runner.

## Localització

Passos per a afegir text nou a la localització:

1- Afegir el text traduit en tots els arxius.arb (ca, es i en):
  Han de tenir aquest format: {"keyword" : "text Traduit"}
  TOTES LES LINIES MENYS LA ÚLTIMA han de tenir coma al final.

2- Substituïr el text per App.Localizations.of(context)?.keyword ?? "Text en català"

3- Si tot esta bé et surtirà error nomes a "keyword" perque no s'ha generat el text encara, fes flutter gen-l10n per arreglar-ho.

Ja hauria de funcionar! Sinó, contacta amb el Salvador. 



