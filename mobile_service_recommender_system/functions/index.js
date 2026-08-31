/**
 * ArtisanLink Cloud Functions
 * Deploy: firebase deploy --only functions
 */
const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();
const db = admin.firestore();

/** Notify client when booking status changes. */
exports.onBookingUpdate = functions.firestore
  .document('bookings/{bookingId}')
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();
    if (!after || before.status === after.status) return null;

    const title = 'Booking update';
    const body = `Your booking is now "${after.status}".`;
    await db.collection('notifications').add({
      userId: after.clientId,
      title,
      body,
      type: 'booking',
      data: { bookingId: context.params.bookingId, status: after.status },
      isRead: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    const userSnap = await db.collection('users').doc(after.clientId).get();
    const token = userSnap.data()?.fcmToken;
    if (token) {
      await admin.messaging().send({
        token,
        notification: { title, body },
        data: { bookingId: context.params.bookingId },
      });
    }
    return null;
  });

/** Recompute artisan average rating when a review is created. */
exports.onReviewCreate = functions.firestore
  .document('reviews/{reviewId}')
  .onCreate(async (snap) => {
    const review = snap.data();
    if (!review?.artisanId) return null;

    const reviews = await db
      .collection('reviews')
      .where('artisanId', '==', review.artisanId)
      .get();

    let sum = 0;
    reviews.forEach((doc) => {
      sum += doc.data().rating || 0;
    });
    const average = reviews.size === 0 ? 0 : sum / reviews.size;

    await db.collection('artisans').doc(review.artisanId).set(
      {
        averageRating: average,
        totalReviews: reviews.size,
      },
      { merge: true },
    );
    return null;
  });

/** Broadcast admin announcements via FCM topic. */
exports.onAnnouncementCreate = functions.firestore
  .document('announcements/{id}')
  .onCreate(async (snap) => {
    const data = snap.data();
    await admin.messaging().send({
      topic: 'all_users',
      notification: {
        title: data.title || 'Announcement',
        body: data.body || '',
      },
    });
    return null;
  });
