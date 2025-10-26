# MCP Servers Setup Guide - New Servers Added

## 📦 New MCP Servers Added

Your `.mcp/config.json` now includes **4 additional MCP servers** (in addition to Firebase and Workspace Manager):

---

## 1. 🐙 GitHub MCP Server
**Purpose:** Manage GitHub issues, pull requests, and repository operations

### Environment Variables Required
```
GITHUB_TOKEN=your_github_personal_access_token
GITHUB_REPOSITORY=Alphanomical007/Homigo
```

### Setup Steps
1. Generate GitHub Personal Access Token:
   - Go to: https://github.com/settings/tokens
   - Click "Generate new token" → "Generate new token (classic)"
   - Select scopes: `repo`, `read:org`, `read:user`
   - Copy the token

2. Set environment variable (Windows PowerShell):
   ```powershell
   $env:GITHUB_TOKEN = "your_token_here"
   ```

3. Or add to `.env` file in `.mcp/`:
   ```
   GITHUB_TOKEN=ghp_xxxxxxxxxxxxxxxxxxxxx
   ```

### Capabilities
- ✅ Create/read/update issues
- ✅ Create/read/merge pull requests
- ✅ Read repository information
- ✅ Manage repository settings

---

## 2. 📊 Sentry MCP Server
**Purpose:** Error tracking and performance monitoring

### Environment Variables Required
```
SENTRY_AUTH_TOKEN=your_sentry_token
SENTRY_ORG=homigo
SENTRY_PROJECT=homigo
```

### Setup Steps
1. Create Sentry account (if not already):
   - Go to: https://sentry.io/
   - Sign up or log in
   - Create project for Homigo

2. Generate auth token:
   - Go to: https://sentry.io/settings/auth-tokens/
   - Create new token with scopes: `event:read`, `issue:read`, `release:create`
   - Copy the token

3. Set environment variables:
   ```powershell
   $env:SENTRY_AUTH_TOKEN = "your_token_here"
   $env:SENTRY_ORG = "homigo"
   $env:SENTRY_PROJECT = "homigo"
   ```

### Capabilities
- ✅ Read error events
- ✅ Read issues
- ✅ Create releases
- ✅ View performance data

---

## 3. 🎨 Figma MCP Server
**Purpose:** Access design files and components

### Environment Variables Required
```
FIGMA_TOKEN=your_figma_token
FIGMA_FILE_KEY=your_figma_file_key
```

### Setup Steps
1. Generate Figma Personal Access Token:
   - Go to: https://www.figma.com/settings
   - Scroll to "Personal access tokens"
   - Create new token, copy it

2. Find your Figma File Key:
   - Open your Figma design file
   - URL looks like: `https://www.figma.com/file/FILE_KEY/Design`
   - Copy the `FILE_KEY` part

3. Set environment variables:
   ```powershell
   $env:FIGMA_TOKEN = "your_token_here"
   $env:FIGMA_FILE_KEY = "abc123xyz"
   ```

### Capabilities
- ✅ Read design files
- ✅ Read comments on designs
- ✅ Write design comments
- ✅ Access design components

---

## 4. ♻️ Firebase MCP (Already Configured)
**Status:** ✅ Already installed and working

---

## 5. 🛠️ Workspace Manager (Already Configured)
**Status:** ✅ Already installed and working

---

## 🚀 Quick Start Checklist

- [ ] Generate GitHub Personal Access Token
- [ ] Generate Sentry Auth Token
- [ ] Generate Figma Personal Access Token
- [ ] Find Figma File Key
- [ ] Set all environment variables
- [ ] Restart VS Code / Copilot Chat
- [ ] Test each server connection

---

## 🔐 Security Notes

### Environment Variables
- **Never commit tokens to Git**
- Store in `.env` file (already in `.gitignore`)
- Or use system environment variables
- Use CI/CD secrets for production

### Current Security Settings
- ✅ Authentication required
- ✅ Data encryption enabled
- ✅ Audit logging enabled
- ✅ Allowed origins configured

---

## 📝 Environment File Template

Create `.mcp/.env` with:
```env
# GitHub Configuration
GITHUB_TOKEN=ghp_your_token_here
GITHUB_REPOSITORY=Alphanomical007/Homigo

# Sentry Configuration
SENTRY_AUTH_TOKEN=sntrys_your_token_here
SENTRY_ORG=homigo
SENTRY_PROJECT=homigo

# Figma Configuration
FIGMA_TOKEN=your_figma_token_here
FIGMA_FILE_KEY=your_figma_file_key_here
```

---

## 🧪 Testing Servers

After setup, test each server:

```powershell
# Test GitHub connection
curl -H "Authorization: token $env:GITHUB_TOKEN" https://api.github.com/user

# Test Sentry connection
curl -H "Authorization: Bearer $env:SENTRY_AUTH_TOKEN" https://sentry.io/api/0/organizations/$env:SENTRY_ORG/

# Test Figma connection
curl -H "X-FIGMA-TOKEN: $env:FIGMA_TOKEN" https://api.figma.com/v1/files/$env:FIGMA_FILE_KEY
```

---

## 📚 Useful Links

- **GitHub MCP:** https://github.com/github/github-mcp-server
- **Sentry Docs:** https://docs.sentry.io/
- **Figma Docs:** https://www.figma.com/developers/api
- **MCP Spec:** https://spec.modelcontextprotocol.io/

---

## ✅ Summary

Your MCP servers are now configured for:
- 🔥 Firebase (Firestore, Auth, Storage, Functions)
- 🛠️ Workspace management
- 🐙 GitHub (Issues, PRs, Code)
- 📊 Sentry (Error tracking)
- 🎨 Figma (Design)

**AWS MCP intentionally excluded** - Using Firebase Emulator instead.

---

**Status:** Ready for configuration  
**Next:** Set environment variables and restart Copilot Chat
