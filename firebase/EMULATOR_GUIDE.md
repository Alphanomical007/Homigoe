# 🔥 Firebase Emulator - Setup Complete & Running Guide

## ✅ Issue Resolution Summary

### **Root Cause Identified:**
The Firebase emulator was working perfectly but kept shutting down because it was receiving SIGINT (Ctrl+C) signals in the shared terminal session.

### **What Was Fixed:**
1. ✅ Corrected corrupted `functions/package.json` (had firebase.json content)
2. ✅ Added `"runtime": "nodejs22"` to firebase.json functions configuration
3. ✅ Updated Node.js engine from 18 to 22
4. ✅ Rebuilt all Cloud Functions successfully
5. ✅ All 5 functions now load and initialize properly

---

## 🚀 How to Start the Emulator

### **Option 1: Double-Click Batch File (Easiest)**
```
📁 firebase/start-emulator.bat
```
Just double-click this file - it will open a dedicated window for the emulator.

### **Option 2: Double-Click PowerShell Script**
```
📁 firebase/start-emulator.ps1
```
Right-click → "Run with PowerShell"

### **Option 3: Manual Command**
```powershell
cd "c:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\firebase"
firebase emulators:start
```

### **Option 4: New Dedicated Window (Recommended)**
```powershell
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'c:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\firebase'; firebase emulators:start"
```

---

## 📊 Emulator Services & Ports

| Service        | Port  | URL                                    |
|----------------|-------|----------------------------------------|
| **Emulator UI** | 4000  | http://127.0.0.1:4000                 |
| **Authentication** | 9099 | http://127.0.0.1:4000/auth           |
| **Firestore**  | 8080  | http://127.0.0.1:4000/firestore       |
| **Functions**  | 5001  | http://127.0.0.1:4000/functions       |
| **Storage**    | 9199  | http://127.0.0.1:4000/storage         |
| **Hosting**    | 5000  | http://127.0.0.1:5000                 |

---

## 🎯 All Cloud Functions Deployed

✅ **stripeWebhook** - HTTP endpoint  
   `http://127.0.0.1:5001/homigo-admin/asia-south1/stripeWebhook`

✅ **createPaymentIntent** - Callable function  
   `http://127.0.0.1:5001/homigo-admin/asia-south1/createPaymentIntent`

✅ **generateInvoice** - HTTP endpoint  
   `http://127.0.0.1:5001/homigo-admin/asia-south1/generateInvoice`

✅ **sendBookingNotification** - Firestore trigger on `bookings/{bookingId}`

✅ **updateProviderStats** - Firestore trigger on `bookings/{bookingId}`

---

## ⚠️ Warnings (Safe to Ignore)

These warnings appear but don't affect functionality:

1. **Java < 21 deprecation** - Your Java 17 works fine, upgrade to 21+ is optional
2. **Project doesn't exist** - This is a demo project, not deployed to real Firebase
3. **firebase-functions 4.9.0** - Works perfectly, upgrading to 5.x would require code changes
4. **Admin SDK config unavailable** - Expected for local emulator with demo project

---

## 🧪 Testing Your Functions

### **Test Stripe Webhook:**
```powershell
Invoke-WebRequest -Uri "http://127.0.0.1:5001/homigo-admin/asia-south1/stripeWebhook" -Method POST
```

### **Test Payment Intent:**
```powershell
Invoke-RestMethod -Uri "http://127.0.0.1:5001/homigo-admin/asia-south1/createPaymentIntent" -Method POST -ContentType "application/json" -Body '{"data": {"amount": 1000}}'
```

### **Test Invoice Generator:**
```powershell
Invoke-WebRequest -Uri "http://127.0.0.1:5001/homigo-admin/asia-south1/generateInvoice" -Method GET
```

### **Test Firestore Triggers:**
1. Open Emulator UI: http://127.0.0.1:4000/firestore
2. Create a document in `bookings` collection
3. Watch the Functions logs to see triggers fire

---

## 🛑 How to Stop the Emulator

Press **Ctrl+C** in the emulator window, then wait for graceful shutdown.

---

## 📝 Next Steps

1. ✅ **Emulator is running** - Access at http://127.0.0.1:4000
2. ✅ **Hosting dashboard** - Access at http://127.0.0.1:5000
3. 🔜 **Run admin panel** - In separate terminal: `npm run dev` in `apps/homigoadmin`
4. 🔜 **Test your functions** - Use the examples above
5. 🔜 **Deploy to real Firebase** - When ready: `firebase deploy`

---

## 🐛 Debugging Tips

### **If emulator won't start:**
1. Check if ports are in use: `netstat -ano | Select-String "8080|5001|9099|5000"`
2. Kill blocking processes: `Stop-Process -Id <PID> -Force`
3. Rebuild functions: `cd functions; npm run build`

### **If functions don't load:**
1. Verify `lib/index.js` exists: `Test-Path "functions\lib\index.js"`
2. Check package.json: `Get-Content functions\package.json`
3. Rebuild: `cd functions; npm run build`

### **View detailed logs:**
```powershell
cd firebase
Get-Content firebase-debug.log -Tail 50
Get-Content functions\firebase-debug.log -Tail 50
```

---

## ✨ Success Indicators

When the emulator starts successfully, you'll see:

```
✔  All emulators ready! It is now safe to connect your app.
i  View Emulator UI at http://127.0.0.1:4000/

+  functions: Loaded functions definitions from source: 
   stripeWebhook, createPaymentIntent, sendBookingNotification, 
   generateInvoice, updateProviderStats.
```

**🎉 Your Firebase backend is now fully operational!**
