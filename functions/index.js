/**
 * Import function triggers from their respective submodules:
 *
 * const {onCall} = require("firebase-functions/v2/https");
 * const {onDocumentWritten} = require("firebase-functions/v2/firestore");
 *
 * See a full list of supported triggers at https://firebase.google.com/docs/functions
 */

// const {onRequest} = require("firebase-functions/v2/https");
// const logger = require("firebase-functions/logger");
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const StreamChat = require("stream-chat").StreamChat;

// Create and deploy your first functions
// https://firebase.google.com/docs/functions/get-started

// exports.helloWorld = onRequest((request, response) => {
//   logger.info("Hello logs!", {structuredData: true});
//   response.send("Hello from Firebase!");
// });

admin.initializeApp();
const apiKey = "tst7fbyqpb3s";
const apiSecret=
"fn33f5u4nre7evfga7bzemvgejexvsfb7zgpmvc6spfp2uptmt24y5f6jxhzvmca";

exports.generateToken = functions.https.onRequest((req, res) => {
  const userId = req.query.userId;

  if (!userId) {
    return res.status(400).send("User  ID is required");
  }

  const serverClient = StreamChat.getInstance(apiKey, apiSecret);
  const token = serverClient.createToken(userId);

  return res.json({token});
});
