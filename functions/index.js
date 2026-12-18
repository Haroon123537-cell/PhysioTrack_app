
const { initializeApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const { getMessaging } = require("firebase-admin/messaging");

const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const logger = require("firebase-functions/logger");

initializeApp();

const db = getFirestore();

exports.notifyPhysiotherapist = onDocumentCreated(
  "connectionRequests/{requestId}",
  async (event) => {
    try {
      // Get the newly created request
      const request = event.data.data();

      const physiotherapistId = request.physiotherapistId;

      // Get physiotherapist's Firestore user document
      const userDoc = await db
        .collection("users")
        .doc(physiotherapistId)
        .get();

      if (!userDoc.exists) {
        logger.error("Physiotherapist not found.");
        return;
      }

      // Get FCM token
      const fcmToken = userDoc.data().fcmToken;

      if (!fcmToken) {
        logger.error("FCM token not found.");
        return;
      }

      // Send notification
      await getMessaging().send({
        token: fcmToken,

        notification: {
          title: "New Patient Request",
          body: "A patient has requested to connect with you.",
        },

        data: {
          requestId: event.params.requestId,
          patientId: request.patientId,
          type: "connection_request",
        },
      });

      logger.info("Notification sent successfully!");
    } catch (error) {
      logger.error("Notification failed:", error);
    }
  }
);
