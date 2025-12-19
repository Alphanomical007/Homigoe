import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import { FieldValue } from 'firebase-admin/firestore';

interface NotificationData {
  userId: string;
  title: string;
  body: string;
  type: 'booking' | 'payment' | 'message' | 'system';
  targetCollection?: 'users' | 'providers';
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

    const { customerId, providerId, status, serviceId, serviceName: existingServiceName } = bookingData;

    try {
      // Use existing service name or fetch if missing (fallback to 'Service')
      let serviceName = existingServiceName || 'Service';

      if (!serviceName && serviceId) {
        const serviceDoc = await admin.firestore().collection('services').doc(serviceId).get();
        serviceName = serviceDoc.data()?.name || 'Service';
      }

      if (isNew) {
        // Only notify provider if status is pending (ready for assignment)
        if (status === 'pending') {
          await createNotification({
            userId: providerId,
            title: 'New Booking Request',
            body: `You have a new booking request for ${serviceName}`,
            type: 'booking',
            targetCollection: 'providers',
            data: {
              bookingId,
              action: 'new_booking',
            },
          });
        }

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
          targetCollection: 'users',
        });
      } else {
        // Booking updated - check status change
        const oldStatus = change.before.data()?.status;

        if (status !== oldStatus) {
          await handleStatusChange(bookingId, status, oldStatus, customerId, providerId, serviceName);
        }

        // Check if provider was assigned
        const oldProviderId = change.before.data()?.providerId;
        if (providerId && providerId !== oldProviderId) {
          await createNotification({
            userId: customerId,
            title: 'Provider Assigned',
            body: `A provider has been assigned to your ${serviceName} service`,
            type: 'booking',
            data: { bookingId, action: 'provider_assigned' },
            targetCollection: 'users',
          });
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
    case 'pending':
      // Status changed to pending (e.g. after payment success) - Notify Provider
      if (oldStatus !== 'pending') {
        await createNotification({
          userId: providerId,
          title: 'New Booking Request',
          body: `You have a new booking request for ${serviceName}`,
          type: 'booking',
          data: {
            bookingId,
            action: 'new_booking',
          },
          targetCollection: 'providers',
        });
      }
      break;

    case 'confirmed':
      await createNotification({
        userId: customerId,
        title: 'Booking Confirmed',
        body: `Your booking for ${serviceName} has been confirmed`,
        type: 'booking',
        data: { bookingId, action: 'booking_confirmed' },
        targetCollection: 'users',
      });
      break;

    case 'in_progress':
      await createNotification({
        userId: customerId,
        title: 'Service Started',
        body: `Your ${serviceName} service has started`,
        type: 'booking',
        data: { bookingId, action: 'booking_started' },
        targetCollection: 'users',
      });
      break;

    case 'completed':
      await createNotification({
        userId: customerId,
        title: 'Service Completed',
        body: `Your ${serviceName} service has been completed`,
        type: 'booking',
        data: { bookingId, action: 'booking_completed' },
        targetCollection: 'users',
      });

      await createNotification({
        userId: providerId,
        title: 'Service Completed',
        body: `You have completed a ${serviceName} service`,
        type: 'booking',
        data: { bookingId, action: 'booking_completed' },
        targetCollection: 'providers',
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
        targetCollection: oldStatus === 'pending' ? 'providers' : 'users',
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
