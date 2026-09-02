const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { initializeApp } = require("firebase-admin/app");
const { getMessaging } = require("firebase-admin/messaging");

initializeApp();

exports.sendPushNotification = onDocumentCreated(
    "push_queue/{docId}",
    async (event) => {
        const snap = event.data;
        if (!snap) return;

        const data = snap.data();
        const token = data.token;
        const title = data.title;
        const body = data.body;
        const extra = data.data || {};

        if (!token) {
            console.log("No token");
            return;
        }

        const message = {
            token: token,
            notification: {
                title: title,
                body: body,
            },
            data: extra,
            android: {
                priority: "high",
                notification: {
                    channelId: "blood_connect_channel",
                    color: "#D3101B",
                },
            },
            apns: {
                payload: {
                    aps: {
                        sound: "default",
                        badge: 1,
                    },
                },
            },
        };

        try {
            const response = await getMessaging().send(message);
            console.log("Push sent:", response);
            await snap.ref.update({ sent: true, response: response });
        } catch (error) {
            console.error("Push failed:", error);
            await snap.ref.update({ sent: false, error: error.message });
        }
    },
);