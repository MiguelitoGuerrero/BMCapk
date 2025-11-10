const admin = require('firebase-admin');

admin.initializeApp({
  credential: admin.credential.cert(require('./serviceAccountKey.json')),
});

const uid = '7n8DV8DBtyZtGckNEDBPzyxmZKJ2'; // confirm this is the UID from Firebase Authentication

async function main() {
  try {
    console.log('Setting admin claim…');
    await admin.auth().setCustomUserClaims(uid, { admin: true });
    const user = await admin.auth().getUser(uid);
    console.log('Current claims:', user.customClaims);
    console.log('Done. Sign out and sign back in with this account.');
  } catch (error) {
    console.error('Failed to set claim:', error);
  } finally {
    process.exit(0);
  }
}

main();

#   node setAdmin.js