# MCP Servers Quick Reference

## 🚀 Quick Start Commands

### Start All MCP Servers
```powershell
# Set environment variables first
$env:RAZORPAY_KEY_ID = "rzp_test_xxxxx"
$env:RAZORPAY_KEY_SECRET = "your_secret"
$env:GITHUB_TOKEN = "your_token"
$env:FLUTTER_ROOT = "C:\path\to\flutter"
```

### Test Individual Servers

**Test Razorpay Server:**
```powershell
cd .mcp
node razorpay-server.js
```

**Test Flutter UI Server:**
```powershell
cd .mcp
node flutter-ui-server.js
```

**Test Workspace Manager:**
```powershell
cd .mcp
node workspace-server.js
```

**Test Firebase Server:**
```powershell
cd firebase/functions/lib
node mcp-server.js
```

---

## 📋 Available Servers (11 Total)

### Custom Servers (4)
1. **firebase-homigo** - Firebase Emulator integration
2. **workspace-manager** - Workspace navigation
3. **razorpay-helper** - Payment integration code generation
4. **flutter-ui** - UI component & pattern generation

### NPM Servers (7)
5. **github** - GitHub operations
6. **atlas** - MongoDB Atlas integration
7. **flutter-dart** - Flutter/Dart SDK tools
8. **ui-components** - Storybook components
9. **memory** - Context persistence
10. **sequential-thinking** - Reasoning chains
11. **api-docs** (Optional) - Swagger/OpenAPI documentation

---

## 💡 Common Use Cases

### 1. Generate Razorpay Payment Integration

**Generate Flutter payment code:**
```json
{
  "tool": "generate_payment_snippet",
  "args": {
    "amount": 999.99,
    "currency": "INR",
    "description": "Service booking payment",
    "platform": "flutter"
  }
}
```

**Generate order creation function:**
```json
{
  "tool": "generate_order_creation",
  "args": {
    "platform": "firebase-function"
  }
}
```

**Generate webhook handler:**
```json
{
  "tool": "generate_webhook_handler",
  "args": {
    "platform": "firebase-function"
  }
}
```

### 2. Generate Flutter UI Components

**Generate shimmer loading card:**
```json
{
  "tool": "generate_widget",
  "args": {
    "widgetType": "shimmer",
    "styling": "material"
  }
}
```

**Generate responsive grid:**
```json
{
  "tool": "generate_responsive_layout",
  "args": {
    "layoutType": "responsive-grid"
  }
}
```

**Generate Riverpod state management:**
```json
{
  "tool": "generate_state_management",
  "args": {
    "pattern": "riverpod",
    "useCase": "booking management"
  }
}
```

### 3. Search Workspace Files

**Find all Dart files:**
```json
{
  "tool": "search_files",
  "args": {
    "pattern": "*.dart",
    "maxDepth": 5
  }
}
```

**List workspace structure:**
```json
{
  "tool": "list_workspace_structure",
  "args": {
    "path": "apps/customer_app",
    "depth": 3
  }
}
```

### 4. Query Firebase Data

**Query bookings collection:**
```json
{
  "tool": "firestore_query",
  "args": {
    "collection": "bookings",
    "limit": 10,
    "orderBy": "createdAt",
    "orderDirection": "desc"
  }
}
```

**Get specific booking:**
```json
{
  "tool": "firestore_get_document",
  "args": {
    "collection": "bookings",
    "documentId": "booking_12345"
  }
}
```

---

## 🔧 Environment Setup

### Required Environment Variables

Create `.env` file in project root:

```env
# Razorpay
RAZORPAY_KEY_ID=rzp_test_xxxxx
RAZORPAY_KEY_SECRET=your_secret_key
RAZORPAY_WEBHOOK_SECRET=your_webhook_secret

# GitHub
GITHUB_TOKEN=ghp_xxxxx
GITHUB_REPOSITORY=Alphanomical007/Homigo

# Firebase
FIREBASE_PROJECT_ID=homigo-local
FIRESTORE_EMULATOR_HOST=127.0.0.1:8080
FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099

# Flutter/Dart
FLUTTER_ROOT=C:\path\to\flutter
DART_SDK=C:\path\to\flutter\bin\cache\dart-sdk

# Workspace
WORKSPACE_ROOT=C:\Users\anike\OneDrive\Desktop\Superongo\Homigo\overhaul\Homigo
```

---

## 📊 Server Comparison

| Server | Type | Best For | Setup Complexity |
|--------|------|----------|------------------|
| firebase-homigo | Custom | Local Firebase testing | Medium |
| workspace-manager | Custom | File navigation | Low |
| razorpay-helper | Custom | Payment integration | Low |
| flutter-ui | Custom | UI development | Low |
| github | NPM | Version control | Low |
| atlas | NPM | Knowledge base | Medium |
| flutter-dart | NPM | Build/test automation | Medium |
| memory | NPM | Context persistence | Low |
| sequential-thinking | NPM | Complex reasoning | Low |

---

## 🛡️ Security Best Practices

### ✅ DO
- Store secrets in environment variables
- Use test keys during development
- Verify webhook signatures
- Enable audit logging
- Restrict allowed directories

### ❌ DON'T
- Commit API keys to git
- Expose secrets on frontend
- Skip signature verification
- Use production keys in dev
- Grant excessive permissions

---

## 🐛 Troubleshooting

### Server Not Starting

**Check Node.js version:**
```powershell
node --version  # Should be v18+
```

**Check dependencies:**
```powershell
cd .mcp
npm list @modelcontextprotocol/sdk
```

### Tool Call Failing

**Enable debug logging:**
Add to config.json:
```json
"logging": {
  "level": "debug"
}
```

**Check logs:**
```powershell
Get-Content .mcp\logs\mcp-server.log -Tail 50
```

### Firebase Emulator Connection Issues

**Verify emulators running:**
```powershell
# Check Firebase UI
Start-Process "http://127.0.0.1:4400"

# Check Firestore
Test-NetConnection -ComputerName 127.0.0.1 -Port 8080
```

---

## 📚 Additional Resources

- [MCP Protocol Specification](https://modelcontextprotocol.io)
- [Razorpay Documentation](https://razorpay.com/docs)
- [Flutter Documentation](https://flutter.dev)
- [Firebase Documentation](https://firebase.google.com/docs)

---

## 🎯 Next Steps

1. **Set up environment variables** - Add all required keys
2. **Test each server** - Verify tools work correctly
3. **Start Firebase emulators** - For firebase-homigo server
4. **Generate payment code** - Use razorpay-helper
5. **Create UI components** - Use flutter-ui server
6. **Commit changes** - Track MCP infrastructure

---

**Last Updated**: 2024
**Total Servers**: 11 (4 custom + 7 NPM)
**Status**: ✅ All servers implemented and ready
