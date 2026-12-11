const { initializeApp, cert, deleteApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");

const hotels = require("./hotels.json");
const serviceAccount = require("C:/Users/User/Documents/SELAB/Lab 6 Motion-Rich Material - Part 2/secrets/tma3084-lab07-firebase-adminsdk.json");

const app = initializeApp({
  credential: cert(serviceAccount),
});

const db = getFirestore(app);

async function importHotels() {
  for (const hotel of hotels) {
    const { id, rooms, ...hotelData } = hotel;

    const hotelRef = db.collection("hotels").doc(id);

    await hotelRef.set(hotelData);

    for (const room of rooms) {
      const { id: roomId, ...roomData } = room;

      await hotelRef.collection("rooms").doc(roomId).set(roomData);
    }

    console.log(`Imported ${hotel.name} (${rooms.length} rooms)`);
  }

  console.log("Hotel import completed!");
}

importHotels()
  .catch((error) => {
    console.error("Import failed:", error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await deleteApp(app);
  });
