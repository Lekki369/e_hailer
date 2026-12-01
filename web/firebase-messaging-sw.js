// Provide Firebase public client settings in the ignored local JS file.
importScripts('firebase-client-config.js');
importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js');

firebase.initializeApp(self.E_HAILER_FIREBASE_CONFIG);

firebase.messaging().onBackgroundMessage(({ notification }) => {
  if (notification) {
    return self.registration.showNotification(notification.title || 'e-Hailer Logistics', {
      body: notification.body || '',
      icon: '/favicon.png',
    });
  }
});
