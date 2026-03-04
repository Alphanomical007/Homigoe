import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

function getUtcDayKey(date: Date): string {
  const year = date.getUTCFullYear();
  const month = String(date.getUTCMonth() + 1).padStart(2, '0');
  const day = String(date.getUTCDate()).padStart(2, '0');
  return `${year}-${month}-${day}`;
}

function isTerminalOfferStatus(status: string): boolean {
  return status === 'ACCEPTED' || status === 'DECLINED' || status === 'EXPIRED';
}

export const trackJobOfferStatusMetrics = functions.firestore
  .document('bookings/{bookingId}/job_offers/{offerId}')
  .onWrite(async (change, context) => {
    if (!change.after.exists) {
      return;
    }

    const beforeStatus = (change.before.exists ? change.before.data()?.status : null) as string | null;
    const afterStatus = (change.after.data()?.status ?? '') as string;

    if (!isTerminalOfferStatus(afterStatus)) {
      return;
    }

    if (beforeStatus === afterStatus) {
      return;
    }

    const dayKey = getUtcDayKey(new Date());
    const dailyRef = db.collection('ops_metrics').doc('job_offer_status_daily').collection('days').doc(dayKey);
    const summaryRef = db.collection('ops_metrics').doc('job_offer_status_summary');

    const batch = db.batch();
    batch.set(
      dailyRef,
      {
        dayKey,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        [`counts.${afterStatus.toLowerCase()}`]: admin.firestore.FieldValue.increment(1),
        [`bookings.${context.params.bookingId}.${afterStatus.toLowerCase()}`]: admin.firestore.FieldValue.increment(1),
      },
      { merge: true },
    );

    batch.set(
      summaryRef,
      {
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        [`totals.${afterStatus.toLowerCase()}`]: admin.firestore.FieldValue.increment(1),
      },
      { merge: true },
    );

    await batch.commit();
  });
