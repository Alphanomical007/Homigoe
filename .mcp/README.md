# 🔗 Homigo MCP Integration

## Overview

This directory contains Model Context Protocol (MCP) server configurations for secure integration between your Homigo project and AI assistants like Claude.

## 🎯 What is MCP?

MCP (Model Context Protocol) is a standardized way for AI assistants to:
- 🔥 Access Firebase services (Firestore, Auth, Storage)
- 📁 Read and write workspace files securely
- 🛠️ Execute project-specific tools
- 🔒 Maintain security boundaries

## 🚀 Setup Instructions

### 1. Install MCP Dependencies

```powershell
cd "C:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\.mcp"
npm install
```

### 2. Build Firebase Functions (including MCP server)

```powershell
cd "..\firebase\functions"
npm install
npm run build
```

### 3. Configure VS Code

The configuration is already set in `.vscode/settings.json`. Restart VS Code to load MCP servers.

### 4. Verify Installation

Check that MCP servers are running in VS Code's MCP panel (usually in the sidebar).

## 🔧 Available MCP Servers

### 1. Firebase MCP Server (`firebase-homigo`)

**Location:** `firebase/functions/lib/mcp-server.js`

**Tools:**
- `firestore_query` - Query Firestore collections
- `firestore_write` - Write/update documents
- `firestore_delete` - Delete documents
- `auth_list_users` - List Firebase Auth users
- `auth_get_user` - Get user details
- `storage_list` - List Storage files
- `get_emulator_status` - Check emulator status

**Example Usage:**
```typescript
// Query all providers
{
  "tool": "firestore_query",
  "args": {
    "collection": "providers",
    "limit": 50
  }
}

// Create a new service
{
  "tool": "firestore_write",
  "args": {
    "collection": "services",
    "data": {
      "name": "Plumbing",
      "category": "Home Services",
      "price": 500
    }
  }
}
```

### 2. Workspace MCP Server (`workspace-manager`)

**Location:** `.mcp/workspace-server.js`

**Tools:**
- `read_workspace_file` - Read files from workspace
- `list_workspace_directory` - List directory contents
- `write_workspace_file` - Write files (with safety checks)
- `search_workspace` - Search for files

**Example Usage:**
```typescript
// Read a config file
{
  "tool": "read_workspace_file",
  "args": {
    "relativePath": "apps/homigoadmin/next.config.ts"
  }
}

// List customer app files
{
  "tool": "list_workspace_directory",
  "args": {
    "relativePath": "apps/customer_app/lib"
  }
}
```

## 🔒 Security Features

### 1. Directory Access Control

Only these directories are accessible:
- ✅ `apps/customer_app`
- ✅ `apps/provider_app`
- ✅ `apps/homigoadmin`
- ✅ `firebase`
- ✅ `cloud_functions`
- ✅ `scripts`

### 2. Restricted Files

These files are **protected** from modification:
- 🚫 `.env` and `.env.local`
- 🚫 `serviceAccountKey.json`
- 🚫 Critical `package.json` files

### 3. Authentication

- MCP requires authentication (configured in `config.json`)
- Audit logging enabled for all operations

### 4. Data Encryption

All data transmitted through MCP is encrypted (when `dataEncryption: true`).

## 📊 Monitoring and Logs

### Log Location

```
.mcp/logs/mcp-server.log
```

### View Logs

```powershell
Get-Content ".mcp/logs/mcp-server.log" -Tail 50 -Wait
```

### Log Rotation

- Max size: 10MB per file
- Max files: 5 (50MB total)
- Old logs automatically archived

## 🔥 Firebase Emulator Integration

MCP automatically connects to Firebase Emulators when running:

**Environment Variables:**
```
FIRESTORE_EMULATOR_HOST=127.0.0.1:8080
FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099
FIREBASE_STORAGE_EMULATOR_HOST=127.0.0.1:9199
```

**Check Status:**
```typescript
{
  "tool": "get_emulator_status"
}
```

## 🛠️ Troubleshooting

### Issue: MCP servers not starting

**Solution:**
1. Check Node.js installed: `node --version` (need v18+)
2. Install dependencies: `cd .mcp && npm install`
3. Build Firebase functions: `cd ../firebase/functions && npm run build`
4. Restart VS Code

### Issue: Permission denied errors

**Solution:**
1. Check path is in `allowedDirectories` (`.mcp/config.json`)
2. Verify file is not in `restrictedPaths`
3. Check file permissions in Windows

### Issue: Firebase tools return errors

**Solution:**
1. Ensure Firebase Emulators are running:
   ```powershell
   cd firebase
   firebase emulators:start
   ```
2. Check emulator status with `get_emulator_status` tool
3. Verify environment variables in `config.json`

### Issue: Cannot write files

**Solution:**
- Check file is not in critical files list
- Verify directory exists
- Ensure sufficient disk space
- Check Windows file permissions

## 🔄 Development Workflow

### Making Changes to MCP Servers

1. **Edit TypeScript source:**
   ```
   firebase/functions/src/mcp-server.ts
   ```

2. **Rebuild:**
   ```powershell
   cd firebase\functions
   npm run build
   ```

3. **Restart MCP server in VS Code**

### Testing MCP Tools

Use VS Code's MCP panel to test tools interactively:
1. Open MCP panel
2. Select `firebase-homigo` server
3. Choose tool
4. Enter parameters
5. View results

## 📚 Advanced Usage

### Custom Tool Creation

Add new tools to `mcp-server.ts`:

```typescript
{
  name: 'my_custom_tool',
  description: 'Does something amazing',
  inputSchema: {
    type: 'object',
    properties: {
      param1: { type: 'string' }
    },
    required: ['param1']
  }
}
```

### Integration with Claude Desktop

Edit `~/Library/Application Support/Claude/claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "homigo": {
      "command": "node",
      "args": [
        "C:/Users/mally/Documents/Mallyajit Codes/Project3/Homigo/firebase/functions/lib/mcp-server.js"
      ]
    }
  }
}
```

## 🎯 Best Practices

1. **Always use relative paths** in workspace operations
2. **Use emulators** for development (never production credentials)
3. **Check permissions** before modifying files
4. **Monitor logs** for security issues
5. **Keep MCP SDK updated** (`npm update @modelcontextprotocol/sdk`)

## 📖 Resources

- [MCP Specification](https://modelcontextprotocol.io/)
- [Firebase Admin SDK](https://firebase.google.com/docs/admin/setup)
- [Homigo Firebase Architecture](../firebase/ARCHITECTURE.md)

## 🆘 Support

If you encounter issues:
1. Check logs: `.mcp/logs/mcp-server.log`
2. Verify Firebase Emulators running
3. Test direct access: `http://localhost:3000`
4. Review VS Code MCP extension output

---

**Status:** ✅ Ready for development with secure Firebase integration!
