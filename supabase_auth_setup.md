# Supabase Authentication Setup

## Overview

This document outlines how to set up Google OAuth authentication with Supabase for a single-page application (SPA) hosted on GitHub Pages.

## Prerequisites

1. A Supabase project already created
2. A Google Cloud Console project
3. Your GitHub repository connected to Supabase (if using GitHub integration for database migrations)

## Setting Up Google OAuth in Supabase

### Step 1: Retrieve Your Supabase Callback URL

1. Open your project in the [Supabase Dashboard](https://supabase.com/dashboard).
2. In the left sidebar, go to **Authentication** > **Sign in / Providers**.
3. Under **Auth Providers**, click **Google**.
4. Copy the **Callback URL (for OAuth)** shown at the bottom of the drawer (it looks like `https://<your-project-ref>.supabase.co/auth/v1/callback`). You will need this for Google Cloud Console.

### Step 2: Configure Google OAuth in Google Cloud Console

1. Go to [Google Cloud Console](https://console.cloud.google.com/).
2. Select your project or create a new one.
3. Navigate to **APIs & Services** > **Credentials**.
4. Click **Create Credentials** > **OAuth client ID** (if prompted, configure your OAuth Consent Screen first).
5. Choose **Web application**.
6. Under **Authorized JavaScript origins**, add your app's domains:
   - For development: `http://localhost:3000`
   - For production: `https://cc.mountainberrycreative.com`
7. Under **Authorized redirect URIs**, paste the **Supabase Callback URL** you copied in Step 1:
   - `https://<your-project-ref>.supabase.co/auth/v1/callback`
8. Click **Create** and note the **Client ID** and **Client Secret**.

### Step 3: Enable Google OAuth in Supabase

1. Return to the **Google** provider drawer in your Supabase dashboard (**Authentication** > **Sign in / Providers** > **Google**).
2. Toggle **Enable Sign in with Google** on.
3. Paste your Google **Client ID** and **Client Secret**.
4. Click **Save**.

### Step 4: Configure URL Settings for GitHub Pages

1. In the Supabase left sidebar under **Authentication**, click **URL Configuration**.
2. Set the **Site URL** to your primary production domain:
   - `https://cc.mountainberrycreative.com`
3. Under **Redirect URLs**, click **Add URL** and add your production wildcard and local development URLs:
   - `https://cc.mountainberrycreative.com**`
   - `http://localhost:3000**` *(optional, for local testing)*
4. Click **Save**.

## Supabase Auth Integration Code

### Initialize Supabase Client in Your App

```javascript
import { createClient } from '@supabase/supabase-js'

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY

export const supabase = createClient(supabaseUrl, supabaseAnonKey)
```

### Authentication Functions

Because GitHub Pages serves static files and does not natively route subpaths like `/auth/callback` without a `404.html` redirect workaround, redirect back to `window.location.origin`. The Supabase JS client will automatically detect the auth session in the URL upon return.

```javascript
// Sign in with Google
async function signInWithGoogle() {
  const { error } = await supabase.auth.signInWithOAuth({
    provider: 'google',
    options: {
      redirectTo: window.location.origin
    }
  })
  
  if (error) {
    console.error('Error signing in:', error)
  }
}

// Handle authentication state changes
supabase.auth.onAuthStateChange((event, session) => {
  if (event === 'SIGNED_IN') {
    // User is signed in
    console.log('User signed in:', session.user)
    // Store user data in your Supabase database
    storeUserData(session.user)
  } else if (event === 'SIGNED_OUT') {
    // User is signed out
    console.log('User signed out')
  }
})

// Store user data in Supabase when they sign in
async function storeUserData(user) {
  const { data, error } = await supabase
    .from('users')
    .upsert({
      id: user.id,
      email: user.email,
      name: user.user_metadata.full_name || user.email.split('@')[0],
      picture: user.user_metadata.avatar_url,
      created_at: new Date()
    })
  
  if (error) {
    console.error('Error storing user data:', error)
  }
}

// Sign out
async function signOut() {
  const { error } = await supabase.auth.signOut()
  
  if (error) {
    console.error('Error signing out:', error)
  }
}
```

## Testing Authentication

1. Make sure your Supabase project is properly connected to your GitHub repository (if using GitHub integration).
2. Push your schema and code changes to your repository.
3. Test the authentication flow in your app:
   - Click "Sign in with Google".
   - Verify that you are redirected to Google for authentication.
   - Confirm that you are redirected back to `https://cc.mountainberrycreative.com` as an authenticated user.
   - Check that the user data is stored in your Supabase `users` table.

## Security Considerations

1. Ensure all tables (including `users`) have **Row Level Security (RLS)** enabled.
2. Configure proper RLS policies so authenticated users can only insert/update/read their own rows.
3. Keep your Supabase `anon` key in frontend code (it is safe to expose publicly when RLS is enabled).
4. Never expose your `service_role` secret key in frontend code or GitHub repositories.
5. Regularly review your authentication settings and policies.

## GitHub Integration Notes

If you're using the Supabase GitHub integration:
1. Schema changes will be automatically deployed when you push to your repository.
2. Make sure your `supabase_setup.sql` (or migration files in `supabase/migrations/`) is committed to your repository.
3. The GitHub integration will handle applying migrations automatically.
