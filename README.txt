ANIMAL FEED CALCULATOR - WEBSITE PROJECT

This project is arranged for a free GitHub Pages deployment. You do NOT need to
install Flutter on your own computer. GitHub Actions builds the Flutter website.

FILES TO UPLOAD TO A NEW GITHUB REPOSITORY:
- lib/main.dart
- pubspec.yaml
- .github/workflows/deploy.yml

STEPS:
1. Sign in to https://github.com/ (create a free account if needed).
2. Create a NEW repository. Suggested name: animal-feed-calculator
   For a public interview demo, choose Public. Do not upload private records.
3. Open the repository, choose Add file > Upload files.
4. Extract this ZIP on your computer first. Upload the CONTENTS of the folder
   (lib folder, pubspec.yaml, and .github folder), not the outer folder itself.
5. Commit the upload to the main branch.
6. Open repository Settings > Pages.
7. Under Build and deployment, set Source to GitHub Actions.
8. Open the Actions tab. Wait for 'Deploy Flutter web to GitHub Pages' to finish
   successfully (green check mark).
9. Open Settings > Pages to see the published website URL. It will usually be:
   https://YOUR-GITHUB-USERNAME.github.io/animal-feed-calculator/

LOGIN FOR THE CURRENT DEMO:
Username: admin
Password: nutrition

IMPORTANT SECURITY NOTE:
The username and password are hardcoded in this demo app. A Flutter web build
makes client-side code inspectable, so this login is NOT secure authentication.
Do not put private farmer/animal records or confidential information on this
public demo. Use sample data only. A real multi-user/public service needs secure
server-side authentication and data storage.

This package was prepared from the supplied Dart source. The deployment workflow
has not been run against your GitHub account; GitHub will perform the web build
when you upload and commit the files.
