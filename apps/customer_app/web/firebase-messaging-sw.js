importScripts("https://www.gstatic.com/firebasejs/8.10.0/firebase-app.js");
importScripts("https://www.gstatic.com/firebasejs/8.10.0/firebase-messaging.js");

// Initialize the Firebase app in the service worker by passing in
// your app's Firebase config object.
// https://firebase.google.com/docs/web/setup#config-object
const firebaseConfig = {
    apiKey: "AIzaSyBr1I8Eiu9oPcpcF6QP4y8_LL_EvfDvLcw",
    authDomain: "homigoe-2025.firebaseapp.com",
    projectId: "homigoe-2025",
    storageBucket: "homigoe-2025.firebasestorage.app",
    messagingSenderId: "937120573964",
    appId: "1:937120573964:web:REPLACE_WITH_YOUR_WEB_APP_ID" // TODO: Update with actual Web App ID from Firebase Console
};

firebase.initializeApp(firebaseConfig);

// Retrieve an instance of Firebase Messaging so that it can handle background
// messages.
const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
    console.log(
        '[firebase-messaging-sw.js] Received background message ',
        payload
    );
    // Customize notification here
    const notificationTitle = payload.notification.title;
    const notificationOptions = {
        body: payload.notification.body,
        icon: '/icons/Icon-192.png'
    };

    self.registration.showNotification(notificationTitle, notificationOptions);
});
