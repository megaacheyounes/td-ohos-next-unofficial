// Import the native N-API module.
// The name 'td_napi' must match the 'nm_modname' in td_napi.cpp
import td_napi from 'libtd_napi.so';

// A simple logger for demonstration purposes
function log(message: string): void {
  console.log(`[TDLib Example] ${message}`);
}

// Main function to run the TDLib client
function runTdlibExample() {
  log("Starting TDLib example...");

  // 1. Create a new TDLib client instance
  const client = td_napi.create();
  log(`TDLib client created with ID: ${client}`);

  if (client === 0) {
    log("Error: Failed to create TDLib client.");
    return;
  }

  // 2. Set an initial authentication state request
  const getAuthStateRequest = {
    "@type": "getAuthorizationState"
  };
  td_napi.send(client, JSON.stringify(getAuthStateRequest));
  log("Sent getAuthorizationState request.");


  // 3. Main event loop to receive updates from TDLib
  const receiveLoop = setInterval(() => {
    // Poll for responses, with a timeout of 1.0 seconds
    const response = td_napi.receive(client, 1.0);

    if (response) {
      const responseObject = JSON.parse(response);
      log(`Received response: ${JSON.stringify(responseObject, null, 2)}`);

      // Example of handling a specific response type
      if (responseObject["@type"] === 'updateAuthorizationState') {
        if (responseObject.authorization_state["@type"] === 'authorizationStateWaitTdlibParameters') {
          log("Setting TDLib parameters...");
          const setParamsRequest = {
            "@type": "setTdlibParameters",
            "parameters": {
              "database_directory": "/data/storage/el2/base/haps/entry/files/tdlib",
              "use_message_database": true,
              "use_secret_chats": true,
              "api_id": 94575, // Replace with your API ID
              "api_hash": "a3406de8d171bb422bb6ddf3bbd800e2", // Replace with your API Hash
              "system_language_code": "en",
              "device_model": "HarmonyOS Device",
              "application_version": "1.0"
            }
          };
          td_napi.send(client, JSON.stringify(setParamsRequest));
        }
      }
    }
  }, 1500); // Check for new messages every 1.5 seconds

  // To stop the loop after some time (e.g., 30 seconds) for this example
  setTimeout(() => {
    clearInterval(receiveLoop);
    log("Example finished.");
  }, 30000);
}

// Run the example
runTdlibExample();

// You can also export the functions to be used in other parts of your ArkTS app
export { runTdlibExample };
