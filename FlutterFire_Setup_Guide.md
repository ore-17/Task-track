# Flutter-Fire Setup Guide

#### Before the Start

During this process, ensure you download a higher or equal version of the Flutter SDK (3.9.2) and Firebase CLI (3.10.0), along with the latest
Long Time Support (LTS) release of Node.js, as Node.js updates frequently. 
Note these are the lowest possible versions. More recent releases are recommended. For example, Firebase CLI version 14.19.1 and Flutter SDK version 3.35.5.

#### Firebase Account

First, create a Firebase account for login. This can be done at https://console.firebase.google.com/.

#### Node.js

Next, get Node.js at this website: https://nodejs.org/en/download. Node.js needs to be added as a PATH variable, so the prebuilt installations work better for easy setup, as they usually do this for you. You can find these in the site text "Or get a prebuilt Node.js® for", then select your system OS and architecture. If unsure, looking up your specific pc/laptop product version architecture gives that info, as some different pc models under the same company can use different architectures. 

With Node.js installed, verify the installation by opening your command prompt and typing: 
node -v
npm -v
This gives the node and node package manager versions installed on your device. 

#### Node Version Manager (Recommended)

Then download the latest Node.js Long Time Support (LTS) release. (Note: This is technically optional, but is highly recommended for working with Node.js.) This can be done with a nvm (Node Version Manager) installation. This can be done by following this guide: https://www.freecodecamp.org/news/node-version-manager-nvm-install-guide/.
After installing nvm, run the following command through your terminal:
nvm -v
This gives the node version manager version installed on your device. To then install the latest LTS release, run the command:
nvm install --lts
This installs the latest LTS version for Node.js. To use it, run:
nvm use `<`version number`>`

#### Firebase CLI

Then, install the Firebase CLI by running: 
npm install -g firebase-tools
Then, verify your version of firebase:
firebase --version
Then, login to your Firebase account with: 
firebase login
Next, follow the login prompts.

#### Flutter SDK

After that, setup your Flutter SDK. To do this, use 'Quick start' if you are using VS Code or 'Custom setup' if you are using another IDE or code editor. Remember the folder you extracted this to for setting up the PATH variable. The setup guide in the Flutter documentation website: https://docs.flutter.dev/get-started guides the setup process depending on your IDE or code editor. With the Flutter SDK installed, navigate to the folder you extracted it to and find the:
flutter/bin
folder. This folder contains the path that needs to be added as a system path variable. If you are on Windows, type Environment Variables in your Windows Explorer bar and click 'Edit the system environment variables', click 'Environment Variables' and add that directory as a new directory in the system variables 'Path' variable. For macOS and Linux users, open Bash, and type:
export PATH="$PATH:[PATH_TO_FLUTTER]"
(replacing path to flutter with your full path of your flutter/bin folder)

Then update the shell with: 
source ~/.bashrc
Then, verify that flutter installed with:
flutter --version

#### Fireflutter CLI

After that, install the FlutterFire CLI with the command:
dart pub global activate flutterfire_cli

Then verify your version of Flutterfire by running:
flutterfire --version

#### Setup Complete

After that, your environment is setup for the project codebase and you can run the app using the flutter run commands. Note that the main code file for flutter-side code is in the lib folder.  