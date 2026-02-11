# How to run the ADHD app on your computer

This guide uses only **copy-paste commands**. Run them one by one in order. If something fails, stop and ask for help (or check the note at the end).

---

## Before you start

You need two things installed on your computer:

1. **Node.js** (to run the app)  
   - If you don’t have it: go to https://nodejs.org and download the “LTS” version, then install it.

2. **Supabase CLI** (to run the database)  
   - On Mac, open the **Terminal** app and run:
   ```bash
   brew install supabase/tap/supabase
   ```
   - If you don’t have “brew”, first install it from https://brew.sh

---

## Step 1: Open the project folder in Terminal

1. Open **Terminal** (on Mac: press `Cmd + Space`, type “Terminal”, press Enter).
2. Go to the project folder. Replace the path below with the real path to your project if it’s different:
   ```bash
   cd /Users/guypeleg/dev/adhd-managment
   ```

---

## Step 2: Start the database (Supabase)

Run this command. Wait until it says something like “Started supabase local development setup”:

```bash
supabase start
```

Leave this terminal window open. The database is now running in the background.

---

## Step 3: Open a second Terminal window

1. Open a **new** Terminal window (e.g. **File → New Window** or `Cmd + N`).
2. Go to the same project folder again:
   ```bash
   cd /Users/guypeleg/dev/adhd-managment
   ```

---

## Step 4: Go into the app folder and install dependencies

```bash
cd app
```

Then:

```bash
npm install
```

Wait until it finishes (no red errors).

---

## Step 5: Start the app

```bash
npm start
```

A page will open in your browser and you’ll see a QR code and some options.

---

## Step 6: Open the app on your phone or simulator

- **On your phone:** Install the **Expo Go** app from the App Store (iPhone) or Play Store (Android). Then scan the QR code shown in the browser with your phone’s camera (iPhone) or with the Expo Go app (Android).
- **On your computer (iPhone simulator):** In the terminal where `npm start` is running, press **`i`** to open the iOS simulator.
- **On your computer (web):** In the same terminal, press **`w`** to open the app in your browser.

---

## When you’re done

- In the terminal where the app is running, press **`Ctrl + C`** to stop the app.
- In the terminal where Supabase is running, run:
  ```bash
  supabase stop
  ```

---

## Quick reference: all commands in order

| Step | Command |
|------|--------|
| 1 | `cd /Users/guypeleg/dev/adhd-managment` |
| 2 | `supabase start` (keep this terminal open) |
| 3 | Open a new terminal, then: `cd /Users/guypeleg/dev/adhd-managment` |
| 4 | `cd app` |
| 5 | `npm install` |
| 6 | `npm start` |
| 7 | Press `i` for iOS simulator, `w` for web, or scan QR code with Expo Go on your phone |

---

## If something goes wrong

- **“command not found: supabase”** → Supabase CLI is not installed. Install it (see “Before you start”).
- **“command not found: npm”** → Node.js is not installed. Install it from https://nodejs.org (LTS).
- **“EADDRINUSE” or “port already in use”** → Another program is using the same port. Close other apps that might use the same ports, or run `supabase stop` and then `supabase start` again.
- **App won’t load or “network error”** → Make sure `supabase start` is still running in the first terminal and that you didn’t run `supabase stop` yet.
