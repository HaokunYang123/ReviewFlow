# ReviewFlow - Easy Setup Guide (30 minutes)

## What You'll Set Up

1. **Supabase** - Free database and login system
2. **Telnyx** - SMS sending (~$3/month)
3. **Vercel** - Free website hosting

No coding required - just copy/paste and click buttons.

---

## STEP 1: Create Supabase Account (5 minutes)

### 1.1 Sign Up
1. Go to **https://supabase.com**
2. Click **"Start your project"**
3. Sign up with GitHub (easiest) or email

### 1.2 Create a Project
1. Click **"New Project"**
2. Fill in:
   - **Name:** `reviewflow`
   - **Database Password:** Create a strong password (save this somewhere!)
   - **Region:** Choose closest to you
3. Click **"Create new project"**
4. Wait 2 minutes for it to set up

### 1.3 Get Your API Keys
1. In your project, click **"Settings"** (gear icon) in left sidebar
2. Click **"API"**
3. You'll see two important values - **copy these to a notepad:**
   ```
   Project URL: https://xxxxxxxxxxxxx.supabase.co
   anon public key: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.xxxxx...
   ```

### 1.4 Create Database Tables
1. Click **"SQL Editor"** in left sidebar
2. Click **"New query"**
3. Copy ALL the text from the file `database/schema.sql` 
4. Paste it in the SQL editor
5. Click **"Run"** (or press Ctrl+Enter)
6. You should see "Success" message

---

## STEP 2: Create Telnyx Account (10 minutes)

### 2.1 Sign Up
1. Go to **https://telnyx.com**
2. Click **"Sign Up"**
3. Fill in your details and verify email

### 2.2 Add Payment Method
1. Go to **"Billing"** in the left menu
2. Add a credit card (you'll only be charged for usage, ~$3/month)

### 2.3 Buy a Phone Number
1. Click **"Numbers"** → **"Search & Buy"**
2. Search for a number in your area code
3. Make sure it shows **"SMS"** capability
4. Click **"Buy"** (~$1/month)
5. **Copy the phone number** (format: +1XXXXXXXXXX)

### 2.4 Create Messaging Profile
1. Click **"Messaging"** → **"Messaging Profiles"**
2. Click **"Add new profile"**
3. Name it: `ReviewFlow`
4. Click **"Save"**
5. **Copy the Profile ID** (looks like: `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`)

### 2.5 Get API Key
1. Click **"API Keys"** in left menu
2. Click **"Create API Key"**
3. Name it: `ReviewFlow`
4. **Copy the API key** (starts with `KEY...`)

### 2.6 Save Your Telnyx Info
You should now have:
```
Phone Number: +1XXXXXXXXXX
Profile ID: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
API Key: KEYxxxxxxxxxxxxxxxxxxxxx
```

---

## STEP 3: Update the Code (5 minutes)

### 3.1 Download the Project
Download the `reviewflow-simple.zip` file and unzip it.

### 3.2 Edit index.html (Login Page)
1. Open `public/index.html` in a text editor (Notepad, VS Code, etc.)
2. Find these lines (around line 150):
   ```javascript
   const SUPABASE_URL = 'YOUR_SUPABASE_URL';
   const SUPABASE_ANON_KEY = 'YOUR_SUPABASE_ANON_KEY';
   ```
3. Replace with your actual values from Step 1.3:
   ```javascript
   const SUPABASE_URL = 'https://xxxxxxxxxxxxx.supabase.co';
   const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.xxxxx...';
   ```
4. Save the file

### 3.3 Edit dashboard.html
1. Open `public/dashboard.html`
2. Find the same lines (around line 650):
   ```javascript
   const SUPABASE_URL = 'YOUR_SUPABASE_URL';
   const SUPABASE_ANON_KEY = 'YOUR_SUPABASE_ANON_KEY';
   ```
3. Replace with your actual values (same as above)
4. Save the file

### 3.4 Edit review.html
1. Open `public/review.html`
2. Find these lines in the script section:
   ```javascript
   const SUPABASE_URL = 'YOUR_SUPABASE_URL';
   const SUPABASE_ANON_KEY = 'YOUR_SUPABASE_ANON_KEY';
   ```
3. Replace with your actual values (same as above)
4. Save the file

---

## STEP 4: Deploy to Vercel (5 minutes)

### 4.1 Create Vercel Account
1. Go to **https://vercel.com**
2. Click **"Sign Up"**
3. Sign up with GitHub (recommended) or email

### 4.2 Install Vercel CLI
1. Open Terminal (Mac) or Command Prompt (Windows)
2. Type this command and press Enter:
   ```
   npm install -g vercel
   ```
   (If you don't have npm, download Node.js from https://nodejs.org first)

### 4.3 Deploy Your Project
1. In Terminal/Command Prompt, navigate to your project folder:
   ```
   cd path/to/reviewflow-simple
   ```
2. Run:
   ```
   vercel
   ```
3. It will ask questions - answer like this:
   - **Set up and deploy?** → Yes
   - **Which scope?** → Select your account
   - **Link to existing project?** → No
   - **Project name?** → reviewflow (or whatever you want)
   - **Directory?** → ./ (just press Enter)
   - **Override settings?** → No

4. Wait for deployment (1-2 minutes)
5. **Copy the URL it gives you** (like `https://reviewflow-xxxxx.vercel.app`)

---

## STEP 5: Test It! (5 minutes)

### 5.1 Create Your Account
1. Go to your Vercel URL (e.g., `https://reviewflow-xxxxx.vercel.app`)
2. Click **"Create Account"**
3. Fill in:
   - **Business Name:** Your business name
   - **Email:** Your email
   - **Password:** Create a password
   - **Google Review URL:** Your Google review link
     - To get this: Google your business → Click "Write a review" → Copy that URL
4. Click **"Create Account"**

### 5.2 Add Telnyx Settings
1. After logging in, click **"Settings"** in the sidebar
2. Scroll to **"Telnyx SMS Configuration"**
3. Enter:
   - **Telnyx API Key:** Your key from Step 2.5
   - **Telnyx Phone Number:** Your number from Step 2.3 (include +1)
   - **Messaging Profile ID:** Your ID from Step 2.4
4. Click **"Save Telnyx Settings"**

### 5.3 Send Your First Review Request
1. Click **"Dashboard"** in sidebar
2. In the **"Review Requests"** tab, enter:
   - **First Name:** Your name (for testing)
   - **Phone Number:** Your phone number
   - **Send Delay:** Send immediately
3. Click **"Send Review Request"**
4. Check your phone - you should receive an SMS!

---

## 🎉 You're Done!

Your review automation system is now live at your Vercel URL.

### How to Use It:

1. **After completing a job**, log into your dashboard
2. Enter the customer's **name and phone number**
3. Click **"Send Review Request"**
4. Customer receives SMS → clicks link → leaves review

### Customer Experience:
- **4-5 stars**: Directed to your Google page to leave public review
- **1-3 stars**: Feedback captured privately (you can follow up)

---

## Troubleshooting

### "SMS not sending"
- Check Telnyx credentials in Settings
- Make sure phone number includes +1
- Check Telnyx dashboard for error logs

### "Can't log in"
- Make sure you updated ALL THREE files with Supabase credentials
- Check browser console for errors (F12 → Console)

### "Page not loading"
- Re-deploy: run `vercel --prod` in terminal
- Check Vercel dashboard for error logs

---

## Monthly Costs

| Service | Cost |
|---------|------|
| Supabase | $0 (free tier) |
| Vercel | $0 (free tier) |
| Telnyx Number | ~$1/month |
| Telnyx SMS | ~$0.004/message |
| **Total (500 SMS/month)** | **~$3/month** |

---

## Adding More Businesses

Since this is multi-tenant, you can manage multiple businesses:

1. Log out
2. Create a new account with different business info
3. Each business has its own:
   - Telnyx settings
   - Client list
   - Review URL

Or contact me to add a "business switcher" feature to manage multiple from one login.
