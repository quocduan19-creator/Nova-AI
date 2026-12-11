// Firebase ID-token verification (production). Uses Application Default Credentials,
// so on Cloud Run no service-account file is needed.
export async function createFirebaseVerifier() {
  const { initializeApp, getApps } = await import('firebase-admin/app');
  const { getAuth } = await import('firebase-admin/auth');
  if (getApps().length === 0) initializeApp();
  return async (idToken) => {
    const decoded = await getAuth().verifyIdToken(idToken);
    return { uid: decoded.uid };
  };
}
