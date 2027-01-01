# Developerz

A Flutter app where developers create a profile, share their projects, vote on each other's work and
follow each other. It talks to a small Express and MongoDB API in the same repository.

![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.12-0175C2?logo=dart&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-20.19+-5FA04E?logo=nodedotjs&logoColor=white)
![Express](https://img.shields.io/badge/Express-5-000000?logo=express&logoColor=white)
![MongoDB](https://img.shields.io/badge/MongoDB-Mongoose_9-47A248?logo=mongodb&logoColor=white)

[Video of the first version](https://www.youtube.com/watch?v=BTSUd7XPxyw) ·
[Google Play listing](https://play.google.com/store/apps/details?id=com.harshitrathi.developerz)

The video and the Play Store listing show the first version, which is older than the code here.

## Features

- Browse recently joined developers and recently added projects without an account
- Search developers and projects by name, skill or technology
- Sign up with an emailed 6-digit code, log in, and reset a forgotten password
- Edit your profile: picture, bio, skills and links to GitHub, LinkedIn, Twitter and your website
- Add, edit and delete your own projects, with a picture, tech stack and links
- Vote a project up or down. Each developer has one vote per project and can switch it
- Follow developers, and see who follows whom

## Screenshots

| Developers | Projects | Project page |
| --- | --- | --- |
| ![Developers](screenshots/developers.jpg) | ![Projects](screenshots/projects.jpg) | ![Project page](screenshots/project.jpg) |

| My profile | Followers | Edit profile |
| --- | --- | --- |
| ![My profile](screenshots/profile.jpg) | ![Followers](screenshots/followers.jpg) | ![Edit profile](screenshots/edit-profile.jpg) |

| Search | Log in | Add a project |
| --- | --- | --- |
| ![Search](screenshots/search.jpg) | ![Log in](screenshots/login.jpg) | ![Add a project](screenshots/add-project.jpg) |

## Tech stack

**App:** Flutter, Provider for state, `http` for requests, and the device's secure storage for the session.
**API:** Express 5, Mongoose, Zod for validation, JSON Web Tokens and bcrypt. Nodemailer sends the codes and
Cloudinary stores pictures when their keys are set.

## Run it locally

You need:

- Flutter 3.44 or newer (`flutter --version`), with Xcode for iOS or the Android SDK and JDK 17 for Android
- Node.js 20.19 or newer (`node --version`)
- MongoDB running on `127.0.0.1:27017`

No external account is needed.

### 1. Start the API

```bash
git clone https://github.com/Harshitr2001/Developerz.git
cd Developerz/backend

npm ci
cp .env.example .env
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"   # paste as JWT_SECRET in .env

npm run seed     # optional demo data
npm run dev
```

The API runs on http://localhost:4211. Open http://localhost:4211/health to check it.
Emails are not sent locally: sign-up and password codes are printed in this terminal.

### 2. Start the app

In a second terminal, with a simulator or emulator open:

```bash
cd Developerz/developerz
flutter pub get
flutter run
```

The app finds the local API by itself on the iOS simulator, in a browser and on the Android emulator. On a
real phone, give it your computer's address on the same network:

```bash
flutter run --dart-define=API_URL=http://192.168.1.20:4211
```

### Demo logins

`npm run seed` creates these accounts. The password for each is `demo-pass-123`. The command refuses to run in
production, on a database that is not local, or when Cloudinary keys are set. Running it again resets only the
demo accounts and their projects.

| Email | Who |
| --- | --- |
| `asha@demo.developerz.test` | Mobile developer with two projects |
| `rohan@demo.developerz.test` | Backend engineer with one project |
| `tara@demo.developerz.test` | New developer with one project and no picture |

`meera@` and `kabir@` exist too.

## Environment variables

Set these in `backend/.env`. The server stops at startup with a clear message when a needed value is missing.

| Name | Needed | Purpose |
| --- | --- | --- |
| `NODE_ENV` | Local | `development` for local work. Production is assumed when it is missing |
| `PORT` | Optional | `4211` by default |
| `DB_URL` | Always | MongoDB address |
| `JWT_SECRET` | Always | Signs sessions, at least 32 characters |
| `SMTP_USER`, `SMTP_PASSWORD` | Production | Email account that sends the codes |
| `SMTP_HOST`, `SMTP_PORT`, `MAIL_FROM` | Optional | Gmail on port 465 by default |
| `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET` | Production | Picture uploads. Empty means the local `uploads/` folder |
| `WEB_ORIGINS` | Web build | Comma-separated origins allowed to call the API |
| `TRUST_PROXY` | Behind a proxy | Number of proxies, so rate limits see the real address |

The app has one setting, `API_URL`, passed with `--dart-define`. Release builds need it.

## Project layout

```text
backend/
  src/config.js     environment settings, checked at startup
  src/routes/       addresses, with their login and validation rules
  src/controllers/  what each address does
  src/services/     sessions, emailed codes, email, picture storage, response shapes
  src/models/       users, projects, skills and one-time codes
  seed/             demo data and its drawn pictures
  test/             API tests
developerz/
  lib/services/     the API client and one service per area
  lib/providers/    the session and the lists on the home tabs
  lib/screens/      one file per page
  lib/widgets/      shared cards, forms and loading states
  test/             unit and widget tests
  integration_test/ a full run against the local API
```

## Commands

| Folder | Command | What it does |
| --- | --- | --- |
| `backend` | `npm test` | Tests accounts, codes, ownership, votes, uploads and settings. Uses its own `developerz_test` database |
| `backend` | `npm run lint` | Lints the API |
| `developerz` | `flutter analyze` | Checks the app's code |
| `developerz` | `flutter test` | Unit and widget tests, no server needed |
| `developerz` | `flutter test integration_test -d <device id>` | Goes through the app as a demo user. Needs the local API and a fresh `npm run seed` |
| `developerz` | `flutter build apk --debug` | Builds an Android app that talks to the emulator's local API |

### Release builds

```bash
flutter build apk --release --dart-define=API_URL=https://your-server.example
```

A Play Store update must be signed with the original key, which is not in this repository. Put its details in
`developerz/android/key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`). Without that file,
release builds are signed with the debug key and the Play Store will not accept them.

## Known limits

- The home tabs show the 20 newest developers and projects, and search shows up to 20 of each. There are no
  further pages.
- Rate limits are kept in memory, so they start over when the server restarts and are not shared between servers.
- Developers can vote on their own projects.
- Accounts cannot be deleted from the app.
- There are no push notifications or messages.
