# MCP Servers Setup Guide - Make Tools Visible to AI

## 🚨 Quick Fix: Make MCP Tools Show Up in GitHub Copilot

The MCP servers are now configured in `.vscode/settings.json` and will be automatically loaded when you use GitHub Copilot in this workspace.

### ✅ What Was Just Configured

**Location**: `.vscode/settings.json`

All 11 MCP servers are now registered:
1. ✅ workspace-manager
2. ✅ firebase-homigo
3. ✅ flutter-ui
4. ✅ flutter-tools
5. ✅ error-monitor
6. ✅ razorpay-helper
7. ✅ ui-design
8. ✅ analytics
9. ✅ api-tester
10. ✅ github-integration
11. ✅ framework-optimizer

---

## 🔄 How to Activate (Choose Your Method)

### **Method 1: Restart VS Code (Recommended)**
```
1. Close VS Code completely
2. Reopen the Homigo workspace
3. The MCP servers will auto-start
4. Check Copilot Chat - tools should now appear
```

### **Method 2: Reload Window**
```
1. Press Ctrl+Shift+P (Windows)
2. Type "Developer: Reload Window"
3. Press Enter
4. MCP servers will reconnect
```

### **Method 3: Disable/Enable Copilot**
```
1. Open Copilot settings
2. Toggle MCP support off, then on
3. Servers will reinitialize
```

---

## 🧪 Test If MCP Tools Are Working

### **In GitHub Copilot Chat, try these prompts:**

```
1. "List available MCP tools"
   → Should show all 11 servers with their tools

2. "Use workspace-manager to list files in .mcp directory"
   → Should execute and show files

3. "Generate a Flutter card component using ui-design"
   → Should generate code using the ui-design server

4. "Analyze this error: MissingPluginException"
   → Should use error-monitor server

5. "Check Firebase emulator status"
   → Should use firebase-homigo server
```

### **Expected Output:**
You should see:
- 🟢 Tool names in green/blue
- ✓ Checkmarks next to executed tools
- Tool responses with results
- "Using tool: [tool-name]" messages

---

## 📋 Configuration Details

### **Workspace Settings** (`.vscode/settings.json`)
```json
{
  "github.copilot.chat.mcp.enabled": true,
  "github.copilot.chat.mcp.servers": {
    "workspace-manager": { ... },
    "firebase-homigo": { ... },
    // ... 9 more servers
  }
}
```

### **Environment Variables (Auto-set)**
- `FIRESTORE_EMULATOR_HOST`: 127.0.0.1:8080
- `FIREBASE_AUTH_EMULATOR_HOST`: 127.0.0.1:9099
- `FIREBASE_STORAGE_EMULATOR_HOST`: 127.0.0.1:9199
- `FIREBASE_PROJECT_ID`: demo-homigo
- `RAZORPAY_KEY_ID`: test_key_id
- `RAZORPAY_KEY_SECRET`: test_key_secret

---

## 🔍 Troubleshooting

### **Issue: Tools still not showing**

**Check 1: MCP Support Enabled**
```
Settings → GitHub Copilot → Enable MCP Support
```

**Check 2: Servers Running**
```powershell
cd .mcp
node health-monitor.js
```

**Check 3: Node.js Version**
```powershell
node --version
# Should be v22.19.0 or higher
```

**Check 4: Dependencies Installed**
```powershell
cd .mcp
npm install
```

**Check 5: Server Files Valid**
```powershell
cd .mcp
node workspace-server.js
# Should print: "Workspace MCP server running on stdio"
# Press Ctrl+C to stop
```

### **Issue: "Cannot find module" errors**

**Solution:**
```powershell
cd .mcp
npm install @modelcontextprotocol/sdk
```

### **Issue: Firebase tools not working**

**Solution: Start emulators first**
```powershell
npx firebase emulators:start --project demo-homigo --only firestore,auth,storage
```

### **Issue: Tools show but don't execute**

**Possible causes:**
1. Server crashed → Check console for errors
2. Invalid arguments → Check tool input schema
3. Timeout → Increase timeout in settings

**Debug:**
```powershell
# Test individual server
cd .mcp
node error-monitor-server.js
# Should start without errors
```

---

## 🎯 Verifying Tools Are Enabled

### **Visual Indicators in Copilot:**

**✅ Tools ARE Enabled When You See:**
- Tool names in colored text (blue/green)
- "Using tool: workspace-manager" messages
- Tool icons (🔧 🛠️) next to responses
- Expandable tool execution details
- "Tools used: 3" summary at bottom

**❌ Tools NOT Enabled When You See:**
- Plain text responses only
- No tool names mentioned
- No execution indicators
- Generic answers without code

---

## 📊 Testing Each Server

### **Copy-paste these into Copilot Chat:**

```
Test 1 - Workspace Manager:
"Use workspace-manager to list files in the apps/customer_app/lib directory"

Test 2 - Firebase:
"Check Firebase emulator status using firebase-homigo"

Test 3 - Flutter UI:
"Generate a Material card component with flutter-ui"

Test 4 - Flutter Tools:
"Use flutter-tools to analyze the customer app"

Test 5 - Error Monitor:
"Analyze this error using error-monitor: setState called after dispose"

Test 6 - Razorpay:
"Generate Razorpay payment code for Flutter using razorpay-helper"

Test 7 - UI Design:
"Get navigation design patterns from ui-design"

Test 8 - Analytics:
"Generate analytics event code using analytics"

Test 9 - API Tester:
"Generate API test code for /bookings endpoint using api-tester"

Test 10 - GitHub:
"Generate a GitHub Actions workflow using github-integration"

Test 11 - Optimizer:
"Get Flutter performance tips from framework-optimizer"
```

---

## 🎬 Quick Start Commands

### **Health Check:**
```powershell
cd .mcp
npm run health
```

### **Start Individual Server (for testing):**
```powershell
cd .mcp
npm run start:workspace      # Test workspace-manager
npm run start:firebase       # Test firebase-homigo
npm run start:flutter-tools  # Test flutter-tools
```

### **Start Firebase Emulators:**
```powershell
npx firebase emulators:start --project demo-homigo
```

---

## 🌟 Expected Behavior After Setup

### **When You Ask Copilot:**
```
"Generate a Riverpod provider for user authentication"
```

### **Copilot Should:**
1. 🔍 Detect it needs `flutter-tools` MCP server
2. 🔧 Call `generate_riverpod_provider` tool
3. ✨ Return generated code with provider boilerplate
4. ✅ Show "Used tool: flutter-tools" indicator

### **You'll See:**
```
🛠️ Using tool: flutter-tools
📝 Calling: generate_riverpod_provider
   - providerType: StateNotifierProvider
   - name: userAuth

[Generated Code Here]
```

---

## 📞 Still Not Working?

### **Last Resort Steps:**

1. **Check VS Code Version**
   - Ensure GitHub Copilot extension is up to date
   - MCP support requires recent versions

2. **Clear Cache**
   ```powershell
   cd $env:LOCALAPPDATA\Programs\Microsoft VS Code
   Remove-Item -Recurse -Force .\Cache, .\Code Cache
   ```

3. **Reinstall Dependencies**
   ```powershell
   cd .mcp
   Remove-Item -Recurse -Force node_modules
   npm install
   ```

4. **Check Settings Syntax**
   - Open `.vscode/settings.json`
   - Verify JSON is valid (no trailing commas, proper quotes)

5. **Enable Debug Logging**
   - VS Code → Help → Toggle Developer Tools
   - Console tab → Look for MCP messages
   - Should see "MCP server connected: workspace-manager" etc.

---

## ✅ Success Checklist

- [ ] `.vscode/settings.json` has MCP configuration
- [ ] VS Code restarted or window reloaded
- [ ] Node.js v22.19.0+ installed
- [ ] Dependencies installed (`npm install` in .mcp)
- [ ] All 11 server files exist and have content
- [ ] Test prompt shows tool execution
- [ ] Tools appear in Copilot's response

---

## 🎉 Once Working, You Can:

✨ Ask AI to generate code using specialized tools  
🔍 Analyze errors with built-in solutions  
🚀 Generate payment integrations instantly  
🎨 Create UI components with best practices  
🧪 Run tests and get formatted results  
📊 Query Firebase with smart caching  
🛠️ Access workspace files efficiently  

**All tools are optimized with caching and best practices!**

---

**Last Updated**: October 28, 2025  
**Version**: 2.0.0  
**Status**: ✅ Configured and Ready
