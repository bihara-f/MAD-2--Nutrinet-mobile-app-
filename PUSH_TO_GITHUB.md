# Push Project to GitHub

## Commands to Run:

```bash
# 1. Check current git status
git status

# 2. Add all files to git
git add .

# 3. Commit with a message
git commit -m "Initial commit: NutriNet Flutter app with Firebase"

# 4. Add your GitHub repository as remote
# Replace YOUR-REPO-NAME with your actual repository name
git remote add origin https://github.com/bihara-f/YOUR-REPO-NAME.git

# 5. Push to GitHub
git push -u origin main

# If the push fails with "main" branch, try:
git push -u origin master
```

## After successful push:

Your project will be available at:
`https://github.com/bihara-f/YOUR-REPO-NAME`

## Important Notes:

1. **Sensitive Files Already Ignored:**
   - `google-services.json` (Firebase config)
   - `build/` folder
   - `.env` files
   
2. **If you get authentication error:**
   - You may need to create a Personal Access Token on GitHub
   - Go to: Settings → Developer settings → Personal access tokens
   - Use the token as your password when pushing

3. **To update repository later:**
   ```bash
   git add .
   git commit -m "Your update message"
   git push
   ```
