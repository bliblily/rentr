const { initializeApp } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");
const { getMessaging } = require("firebase-admin/messaging");
const { setGlobalOptions } = require("firebase-functions/v2");
const {
  onDocumentCreated,
  onDocumentUpdated,
  onDocumentWritten,
} = require("firebase-functions/v2/firestore");
const logger = require("firebase-functions/logger");

initializeApp();
setGlobalOptions({ region: "us-central1", maxInstances: 10 });

const db = getFirestore();

function notificationPath(userId, notificationId) {
  return db
    .collection("notifications")
    .doc(userId)
    .collection("items")
    .doc(notificationId);
}

async function createNotification(userId, notification) {
  if (!userId || userId.startsWith("manual-")) return;
  await notificationPath(userId, notification.id).create({
    title: notification.title,
    body: notification.body,
    type: notification.type,
    category: notification.category,
    link: notification.link,
    read: false,
    createdAt: FieldValue.serverTimestamp(),
  }).catch((error) => {
    if (error.code === 6 || error.code === "already-exists") return;
    throw error;
  });
}

async function notifyUsers(userIds, notification) {
  await Promise.all(
    [...new Set(userIds.filter(Boolean))].map((userId) =>
      createNotification(userId, notification),
    ),
  );
}

exports.sendNotificationPush = onDocumentCreated(
  "notifications/{userId}/items/{notificationId}",
  async (event) => {
    const data = event.data.data();
    const userRef = db.collection("users").doc(event.params.userId);
    const userSnapshot = await userRef.get();
    if (!userSnapshot.exists) return;

    const user = userSnapshot.data();
    const prefs = user.notificationPrefs || {};
    if (prefs.push === false || prefs[data.category] === false) return;

    const tokens = [...new Set(user.fcmTokens || [])].filter(Boolean);
    if (tokens.length === 0) return;

    for (let offset = 0; offset < tokens.length; offset += 500) {
      const batch = tokens.slice(offset, offset + 500);
      const result = await getMessaging().sendEachForMulticast({
        tokens: batch,
        notification: { title: data.title, body: data.body },
        data: {
          link: data.link || "/notifications",
          notificationId: event.params.notificationId,
          notificationType: data.type || "update",
        },
        webpush: {
          fcmOptions: { link: data.link || "/notifications" },
        },
      });

      const invalidTokens = [];
      result.responses.forEach((response, index) => {
        if (
          !response.success &&
          [
            "messaging/invalid-registration-token",
            "messaging/registration-token-not-registered",
          ].includes(response.error?.code)
        ) {
          invalidTokens.push(batch[index]);
        }
      });
      if (invalidTokens.length > 0) {
        await userRef.update({
          fcmTokens: FieldValue.arrayRemove(...invalidTokens),
        });
      }

      const failedCount = result.failureCount - invalidTokens.length;
      if (failedCount > 0) {
        logger.warn("Some notification pushes failed", {
          userId: event.params.userId,
          failedCount,
        });
      }
    }
  },
);

exports.notifyTenantsOfAnnouncement = onDocumentCreated(
  "announcements/{announcementId}",
  async (event) => {
    const announcement = event.data.data();
    const tenancies = await db
      .collection("tenancies")
      .where("houseId", "==", announcement.houseId)
      .get();
    const recipients = tenancies.docs
      .map((doc) => doc.data())
      .filter((tenancy) => tenancy.status === "active")
      .map((tenancy) => tenancy.tenantId);
    await notifyUsers(recipients, {
      id: `announcement_${event.params.announcementId}`,
      title: "New announcement",
      body: announcement.title || "Your owner posted an announcement.",
      type: "announcement",
      category: "news",
      link: "/tenant/announcements",
    });
  },
);

exports.notifyOwnerOfMaintenanceRequest = onDocumentCreated(
  "maintenanceRequests/{requestId}",
  async (event) => {
    const request = event.data.data();
    await createNotification(request.ownerId, {
      id: `maintenance_request_${event.params.requestId}`,
      title: "New maintenance request",
      body: `${request.tenantName} · ${request.roomLabel}: ${request.title}`,
      type: "maintenance_request",
      category: "news",
      link: `/owner/maintenance/${event.params.requestId}`,
    });
  },
);

exports.notifyTenantOfMaintenanceCompletion = onDocumentUpdated(
  "maintenanceRequests/{requestId}",
  async (event) => {
    const before = event.data.before.data();
    const after = event.data.after.data();
    if (before.status === "done" || after.status !== "done") return;

    await createNotification(after.tenantId, {
      id: `maintenance_completed_${event.params.requestId}`,
      title: "Maintenance request completed",
      body: `${after.title} for ${after.roomLabel} has been marked complete.`,
      type: "maintenance_completed",
      category: "news",
      link: "/tenant/requests",
    });
  },
);

exports.notifyUsersOfPaymentUpdates = onDocumentWritten(
  "payments/{paymentId}",
  async (event) => {
    const before = event.data.before.exists ? event.data.before.data() : null;
    const after = event.data.after.exists ? event.data.after.data() : null;
    if (!after) return;

    const duesUpdatedAt = after.duesUpdatedAt;
    const previousDuesUpdatedAt = before?.duesUpdatedAt;
    const duesWereUpdated =
      duesUpdatedAt &&
      (!previousDuesUpdatedAt ||
        duesUpdatedAt.toMillis() !== previousDuesUpdatedAt.toMillis());
    if (duesWereUpdated) {
      const amountDue = Number(after.amountDue || 0).toLocaleString("en-PH");
      await createNotification(after.tenantId, {
        id: `dues_${event.params.paymentId}_${duesUpdatedAt.toMillis()}`,
        title: "Monthly dues updated",
        body: `${after.month}: total due is ₱${amountDue}.`,
        type: "dues_posted",
        category: "rent",
        link: "/tenant/payments",
      });
    }

    const wasComplete =
      before &&
      Number(before.amountDue || 0) > 0 &&
      Number(before.amountPaid || 0) >= Number(before.amountDue || 0);
    const isComplete =
      Number(after.amountDue || 0) > 0 &&
      Number(after.amountPaid || 0) >= Number(after.amountDue || 0);
    if (!wasComplete && isComplete) {
      await createNotification(after.tenantId, {
        id: `payment_completed_${event.params.paymentId}_${event.id}`,
        title: "Payment completed",
        body: `Your ${after.month} payment has been marked as paid.`,
        type: "payment_completed",
        category: "rent",
        link: "/tenant/payments",
      });
    }
  },
);

exports.notifyOwnerOfNewApplication = onDocumentCreated(
  "applications/{applicationId}",
  async (event) => {
    const application = event.data.data();
    await createNotification(application.ownerId, {
      id: `application_${event.params.applicationId}`,
      title: "New rental application",
      body: `${application.tenantName} applied for ${application.roomLabel}.`,
      type: "application_update",
      category: "news",
      link: "/owner",
    });
  },
);

exports.notifyTenantOfApplicationDecision = onDocumentUpdated(
  "applications/{applicationId}",
  async (event) => {
    const before = event.data.before.data();
    const after = event.data.after.data();
    if (
      before.status === after.status ||
      !["approved", "rejected"].includes(after.status)
    ) {
      return;
    }

    const approved = after.status === "approved";
    await createNotification(after.tenantId, {
      id: `application_${event.params.applicationId}_${after.status}`,
      title: approved ? "Application approved" : "Application update",
      body: approved
        ? `Your application for ${after.roomLabel} was approved.`
        : `Your application for ${after.roomLabel} was not approved.`,
      type: "application_update",
      category: "news",
      link: "/tenant/applications",
    });
  },
);

exports.notifyOwnerOfNewInquiry = onDocumentCreated(
  "inquiries/{inquiryId}",
  async (event) => {
    const inquiry = event.data.data();
    await createNotification(inquiry.ownerId, {
      id: `inquiry_${event.params.inquiryId}`,
      title: "New inquiry",
      body: `${inquiry.tenantName} sent a message about ${inquiry.roomLabel || inquiry.houseName}.`,
      type: "inquiry",
      category: "news",
      link: "/owner/inquiries",
    });
  },
);

exports.notifyInquiryParticipants = onDocumentCreated(
  "inquiries/{inquiryId}/messages/{messageId}",
  async (event) => {
    const message = event.data.data();
    const inquirySnapshot = await db
      .collection("inquiries")
      .doc(event.params.inquiryId)
      .get();
    if (!inquirySnapshot.exists) return;

    const inquiry = inquirySnapshot.data();
    const isTenant = message.senderId === inquiry.tenantId;
    const recipientId = isTenant ? inquiry.ownerId : inquiry.tenantId;
    const link = isTenant ? "/owner/inquiries" : "/tenant";
    const preview =
      message.text.length > 100
        ? `${message.text.substring(0, 100)}…`
        : message.text;
    await createNotification(recipientId, {
      id: `inquiry_message_${event.params.messageId}`,
      title: `Message from ${message.senderName}`,
      body: preview,
      type: "inquiry_message",
      category: "news",
      link,
    });
  },
);

