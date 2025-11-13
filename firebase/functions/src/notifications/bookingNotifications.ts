import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import { FieldValue } from 'firebase-admin/firestore';

interface NotificationData {
  userId: string;
  title: string;
  body: string;
  type: 'booking' | 'payment' | 'message' | 'system';
  data?: Record<string, any>;
}

/**
 * Sends notifications when booking status changes
 * Triggered by Firestore write on bookings collection
 */
export const sendBookingNotification = functions
  .region('asia-south1')
  .firestore.document('bookings/{bookingId}')
  .onWrite(async (change: any, context: any) => {
    const bookingId = context.params.bookingId;
    
    // Check if this is a new booking or an update
    const isNew = !change.before.exists;
    const bookingData = change.after.data();

    if (!bookingData) {
      return; // Booking was deleted
    }

    const { customerId, providerId, status, serviceId } = bookingData;

    try {
      // Get service details
      const serviceDoc = await admin.firestore().collection('services').doc(serviceId).get();
      const serviceName = serviceDoc.data()?.name || 'Service';

      if (isNew) {
        // New booking created - notify provider
        await createNotification({
          userId: providerId,
          title: 'New Booking Request',
          body: `You have a new booking request for ${serviceName}`,
          type: 'booking',
          data: {
            bookingId,
            action: 'new_booking',
          },
        });

        // Confirm to customer
        await createNotification({
          userId: customerId,
          title: 'Booking Submitted',
          body: `Your booking for ${serviceName} has been submitted`,
          type: 'booking',
          data: {
            bookingId,
            action: 'booking_created',
          },
        });
      } else {
        // Booking updated - check status change
        const oldStatus = change.before.data()?.status;
        
        if (status !== oldStatus) {
          await handleStatusChange(bookingId, status, oldStatus, customerId, providerId, serviceName);
        }
      }
    } catch (error) {
      functions.logger.error('Error sending booking notification:', error);
    }
  });

async function handleStatusChange(
  bookingId: string,
  newStatus: string,
  oldStatus: string,
  customerId: string,
  providerId: string,
  serviceName: string
) {
  switch (newStatus) {
    case 'confirmed':
      await createNotification({
        userId: customerId,
        title: 'Booking Confirmed',
        body: `Your booking for ${serviceName} has been confirmed`,
        type: 'booking',
        data: { bookingId, action: 'booking_confirmed' },
      });
      break;

    case 'in_progress':
      await createNotification({
        userId: customerId,
        title: 'Service Started',
        body: `Your ${serviceName} service has started`,
        type: 'booking',
        data: { bookingId, action: 'booking_started' },
      });
      break;

    case 'completed':
      await createNotification({
        userId: customerId,
        title: 'Service Completed',
        body: `Your ${serviceName} service has been completed`,
        type: 'booking',
        data: { bookingId, action: 'booking_completed' },
      });
      
      await createNotification({
        userId: providerId,
        title: 'Service Completed',
        body: `You have completed a ${serviceName} service`,
        type: 'booking',
        data: { bookingId, action: 'booking_completed' },
      });
      break;

    case 'canceled':
      const notifyUserId = oldStatus === 'pending' ? providerId : customerId;
      await createNotification({
        userId: notifyUserId,
        title: 'Booking Canceled',
        body: `The ${serviceName} booking has been canceled`,
        type: 'booking',
        data: { bookingId, action: 'booking_canceled' },
      });
      break;
  }
}

async function createNotification(data: NotificationData) {
  await admin.firestore().collection('notifications').add({
    ...data,
    isRead: false,
    createdAt: FieldValue.serverTimestamp(),
  });
}
