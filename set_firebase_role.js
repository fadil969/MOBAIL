const admin = require('firebase-admin');

const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

async function setRoleForAllUsers(nextPageToken) {
  const result = await admin.auth().listUsers(1000, nextPageToken);

  for (const user of result.users) {
    await admin.auth().setCustomUserClaims(user.uid, {
      role: 'authenticated',
    });

    console.log(`Role authenticated ditambahkan ke user: ${user.uid}`);
  }

  if (result.pageToken) {
    await setRoleForAllUsers(result.pageToken);
  }
}

setRoleForAllUsers()
  .then(() => {
    console.log('Selesai menambahkan role authenticated ke semua user.');
    process.exit(0);
  })
  .catch((error) => {
    console.error('Gagal:', error);
    process.exit(1);
  });