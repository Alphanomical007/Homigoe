const fs = require('fs');
const path = require('path');
const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require('@firebase/rules-unit-testing');

async function main() {
  const summary = [];

  const configPath = path.resolve('firebase', 'unified_project_config.json');
  const rulesPath = path.resolve('firebase', 'firestore', 'firestore.rules');

  if (!fs.existsSync(configPath)) {
    console.error('[firestore_rules_test] FAIL: Missing firebase/unified_project_config.json');
    process.exitCode = 1;
    return;
  }

  if (!fs.existsSync(rulesPath)) {
    console.error('[firestore_rules_test] FAIL: Missing firebase/firestore.rules');
    process.exitCode = 1;
    return;
  }

  const config = JSON.parse(fs.readFileSync(configPath, 'utf8'));
  const rules = fs.readFileSync(rulesPath, 'utf8');

  const projectId = config.projectId || 'homigoe-rules-test';

  const testEnv = await initializeTestEnvironment({
    projectId,
    firestore: {
      rules,
    },
  });

  const customerContext = testEnv.authenticatedContext('customer-test');
  const providerContext = testEnv.authenticatedContext('provider-test');
  const adminContext = testEnv.authenticatedContext('admin-test');

  async function record(name, action, expectSuccess = true) {
    try {
      if (expectSuccess) {
        await assertSucceeds(action());
      } else {
        await assertFails(action());
      }
      summary.push({ name, status: 'PASS' });
    } catch (error) {
      summary.push({ name, status: 'FAIL', error: error && error.message ? error.message : String(error) });
    }
  }

  const customerDb = customerContext.firestore();
  const providerDb = providerContext.firestore();
  const adminDb = adminContext.firestore();

  const notificationId = 'notification-test';

  await testEnv.withSecurityRulesDisabled(async (context) => {
    const setupDb = context.firestore();
    await setupDb.collection('users').doc('customer-test').set({
      uid: 'customer-test',
      role: 'customer',
      email: 'customer@example.com',
    });
    await setupDb.collection('users').doc('provider-test').set({
      uid: 'provider-test',
      role: 'provider',
      email: 'provider@example.com',
    });
    await setupDb.collection('admins').doc('admin-test').set({
      issuedAt: new Date().toISOString(),
    });
    await setupDb
      .collection('notificationFeeds')
      .doc('provider-test')
      .collection('items')
      .doc(notificationId)
      .set({
        notificationId,
        userId: 'provider-test',
        title: 'Inbox seed',
        type: 'system_alert',
        createdAt: new Date().toISOString(),
        isRead: false,
      });
    await setupDb.collection('notificationInbox').doc('provider-test').set({
      userId: 'provider-test',
      unreadCount: 1,
      lastNotification: {
        notificationId,
        title: 'Inbox seed',
        type: 'system_alert',
        createdAt: new Date().toISOString(),
      },
      updatedAt: new Date().toISOString(),
    });
  });

  await record('admin:create_notification', () =>
    adminDb.collection('notifications').doc(notificationId).set({
      userId: 'provider-test',
      title: 'System Maintenance',
      body: 'Expect downtime at midnight.',
      type: 'system_alert',
      metadata: { severity: 'info' },
      channels: { inApp: true },
      isRead: false,
      createdAt: new Date().toISOString(),
    }),
  );

  await record('provider:read_notification', () =>
    providerDb.collection('notifications').doc(notificationId).get(),
  );

  await record(
    'customer:read_foreign_notification_denied',
    () => customerDb.collection('notifications').doc(notificationId).get(),
    false,
  );

  await record('provider:read_notification_feed', () =>
    providerDb.collection('notificationFeeds').doc('provider-test').collection('items').get(),
  );

  await record(
    'customer:read_foreign_feed_denied',
    () => customerDb.collection('notificationFeeds').doc('provider-test').collection('items').get(),
    false,
  );

  await record('provider:read_inbox_summary', () =>
    providerDb.collection('notificationInbox').doc('provider-test').get(),
  );

  console.log('[firestore_rules_test] Results');
  summary.forEach((item) => {
    console.log(` - ${item.name}: ${item.status}`);
    if (item.error) {
      console.log(`   error: ${item.error}`);
    }
  });

  const failures = summary.filter((item) => item.status === 'FAIL');
  if (failures.length > 0) {
    process.exitCode = 1;
  }

  await testEnv.cleanup();
}

main().catch((error) => {
  console.error('[firestore_rules_test] Unexpected error', error);
  process.exitCode = 1;
});
